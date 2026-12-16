/* eslint-disable valid-jsdoc */
const {
  onDocumentCreated,
  onDocumentUpdated,
} = require("firebase-functions/v2/firestore");
const {onSchedule} = require("firebase-functions/v2/scheduler");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {setGlobalOptions} = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();
const {FieldValue, Timestamp} = admin.firestore;

const OFFER_TIMEOUT_MS = 45 * 1000;
const STUCK_ORDER_MS = 60 * 60 * 1000;
const DISPATCHABLE_STATUSES = [
  "readyForPickup",
  "driverAssigned",
  "onTheWayToMerchant",
  "atMerchant",
  "pickedUp",
  "onTheWay",
];

setGlobalOptions({maxInstances: 10, region: "us-central1"});

/**
 * Writes an immutable operational event to the audit log.
 */
async function logAudit(action, documentId, previousState, newState, notes) {
  await db.collection("audit_logs").add({
    action,
    documentId,
    previousState,
    newState,
    notes,
    timestamp: FieldValue.serverTimestamp(),
  });
}

/**
 * Converts Firestore and JavaScript timestamp values to Date.
 */
function toDate(value) {
  if (!value) return null;
  if (value instanceof Timestamp) return value.toDate();
  if (value.toDate instanceof Function) return value.toDate();
  return value instanceof Date ? value : null;
}

/**
 * Checks that a coordinate is a finite number.
 */
function isValidCoordinate(value) {
  return typeof value === "number" && Number.isFinite(value);
}

/**
 * Calculates the great-circle distance between two coordinates.
 */
function haversineKm(lat1, lng1, lat2, lng2) {
  const radians = (degrees) => (degrees * Math.PI) / 180;
  const earthRadiusKm = 6371;
  const deltaLat = radians(lat2 - lat1);
  const deltaLng = radians(lng2 - lng1);
  const a = Math.sin(deltaLat / 2) ** 2 +
    Math.cos(radians(lat1)) *
    Math.cos(radians(lat2)) *
    Math.sin(deltaLng / 2) ** 2;
  return earthRadiusKm * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

/**
 * Scores a driver using distance, rating, and current workload.
 */
function scoreDriver(driver, distanceKm) {
  const rating = Number.isFinite(driver.rating) ? driver.rating : 5;
  const workload = Number.isFinite(driver.activeOrders) ?
    driver.activeOrders :
    0;
  return rating * 10 - distanceKm * 10 - workload * 20;
}

/**
 * Sends one FCM notification and removes invalid tokens.
 */
async function sendUserNotification(uid, title, body, data = {}) {
  if (!uid) return;
  if (process.env.FUNCTIONS_EMULATOR === "true") {
    console.info(`FCM skipped in emulator mode for uid=${uid}.`);
    return;
  }
  const user = await db.collection("users").doc(uid).get();
  const userData = user.data() || {};
  const token = userData.fcmToken;
  if (!token) return;

  try {
    await admin.messaging().send({
      token,
      notification: {title, body},
      data: Object.fromEntries(
          Object.entries(data).map(([key, value]) => [key, String(value)]),
      ),
    });
  } catch (error) {
    if (error.code === "messaging/registration-token-not-registered" ||
      error.code === "messaging/invalid-registration-token") {
      await user.ref.update({
        fcmToken: FieldValue.delete(),
        fcmTokenUpdatedAt: FieldValue.serverTimestamp(),
      });
      return;
    }
    throw error;
  }
}

/**
 * Resolves the merchant account that owns a sub-order.
 */
async function getMerchantOwnerUid(merchantId) {
  if (!merchantId) return null;
  const merchant = await db.collection("merchants").doc(merchantId).get();
  return merchant.exists ? merchant.data().ownerUid || null : null;
}

/**
 * Sends an order update to every party with a registered token.
 */
async function notifyOrderParties(orderData, title, body, data) {
  const merchantOwnerUid = orderData.merchantOwnerUid ||
    await getMerchantOwnerUid(orderData.merchantId);
  const recipients = new Set([
    orderData.userId,
    merchantOwnerUid,
    orderData.driverId,
  ]);
  await Promise.all(
      [...recipients]
          .filter(Boolean)
          .map((uid) => sendUserNotification(uid, title, body, data)),
  );
}

/**
 * Selects the best eligible driver for an order.
 */
async function chooseDriver(orderData, rejectedDrivers) {
  const merchantLat = Number(orderData.merchantLat);
  const merchantLng = Number(orderData.merchantLng);
  if (!isValidCoordinate(merchantLat) || !isValidCoordinate(merchantLng)) {
    return null;
  }

  const driversSnap = await db.collection("drivers")
      .where("isOnline", "==", true)
      .where("isAvailable", "==", true)
      .where("isApproved", "==", true)
      .get();

  let best = null;
  driversSnap.forEach((doc) => {
    if (rejectedDrivers.includes(doc.id)) return;
    const driver = doc.data();
    const lat = Number(driver.lat);
    const lng = Number(driver.lng);
    if (!isValidCoordinate(lat) || !isValidCoordinate(lng)) return;

    const distanceKm = haversineKm(merchantLat, merchantLng, lat, lng);
    const candidate = {
      id: doc.id,
      distanceKm,
      score: scoreDriver(driver, distanceKm),
    };
    if (!best || candidate.score > best.score) best = candidate;
  });
  return best;
}

/**
 * Creates a short-lived driver offer without changing the client state model.
 */
async function runDispatchEngine(orderId, orderData) {
  if (orderData.status !== "readyForPickup" || orderData.driverId) return;

  const currentOfferExpiresAt = toDate(orderData.offerExpiresAt);
  if (orderData.notifiedDriverId &&
    currentOfferExpiresAt &&
    currentOfferExpiresAt > new Date()) {
    return;
  }

  const rejectedDrivers = Array.isArray(orderData.rejectedDrivers) ?
    orderData.rejectedDrivers :
    [];
  const bestDriver = await chooseDriver(orderData, rejectedDrivers);
  const orderRef = db.collection("sub_orders").doc(orderId);

  if (!bestDriver) {
    await orderRef.update({
      status: "driverUnavailable",
      notifiedDriverId: FieldValue.delete(),
      offerExpiresAt: FieldValue.delete(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    await notifyOrderParties(
        orderData,
        "لا يوجد سائق متاح",
        "سيتم إعادة محاولة إسناد طلبك تلقائيًا.",
        {type: "driver_unavailable", orderId},
    );
    return;
  }

  const expiresAt = Timestamp.fromDate(
      new Date(Date.now() + OFFER_TIMEOUT_MS),
  );
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(orderRef);
    const latest = snapshot.data();
    if (!snapshot.exists || latest.status !== "readyForPickup" ||
      latest.driverId || latest.notifiedDriverId) {
      return;
    }
    transaction.update(orderRef, {
      notifiedDriverId: bestDriver.id,
      offerExpiresAt: expiresAt,
      dispatchAttempts: FieldValue.increment(1),
      updatedAt: FieldValue.serverTimestamp(),
    });
  });

  await sendUserNotification(
      bestDriver.id,
      "طلب توصيل جديد",
      `لديك طلب قريب (${bestDriver.distanceKm.toFixed(1)} كم).`,
      {type: "delivery_offer", orderId},
  );
}

exports.onSubOrderCreate = onDocumentCreated(
    "sub_orders/{orderId}",
    async (event) => {
      const orderData = event.data.data();
      const merchantOwnerUid = orderData.merchantOwnerUid ||
        await getMerchantOwnerUid(orderData.merchantId);
      if (!merchantOwnerUid) return;
      await notifyOrderParties(
          {...orderData, userId: null, driverId: null, merchantOwnerUid},
          "طلب جديد",
          "لديك طلب جديد يحتاج إلى المراجعة.",
          {type: "new_order", orderId: event.params.orderId},
      );
    },
);

exports.onSubOrderUpdate = onDocumentUpdated(
    "sub_orders/{orderId}",
    async (event) => {
      const before = event.data.before.data();
      const after = event.data.after.data();
      const orderId = event.params.orderId;
      const statusChanged = before.status !== after.status;
      const rejectionChanged = JSON.stringify(before.rejectedDrivers || []) !==
      JSON.stringify(after.rejectedDrivers || []);

      if (after.status === "readyForPickup" &&
        (statusChanged || rejectionChanged)) {
        await runDispatchEngine(orderId, after);
      }

      if (statusChanged) {
        await notifyOrderParties(
            after,
            "تحديث حالة الطلب",
            `حالة طلبك الآن: ${after.status}`,
            {type: "order_status", orderId, status: after.status},
        );
        if (["cancelled", "rejected", "delivered", "driverUnavailable"]
            .includes(after.status)) {
          await logAudit(
              "STATUS_CHANGE",
              orderId,
              before.status,
              after.status,
              "Order lifecycle state changed",
          );
        }
      }
    },
);

exports.offerTimeoutRecovery = onSchedule("every 1 minutes", async () => {
  const now = Timestamp.now();
  const snap = await db.collection("sub_orders")
      .where("status", "==", "readyForPickup")
      .where("offerExpiresAt", "<=", now)
      .limit(100)
      .get();

  await Promise.all(snap.docs.map(async (doc) => {
    let expired = false;
    await db.runTransaction(async (transaction) => {
      const current = await transaction.get(doc.ref);
      const data = current.data();
      if (!current.exists || data.status !== "readyForPickup" ||
        !data.notifiedDriverId) {
        return;
      }
      const expiresAt = toDate(data.offerExpiresAt);
      if (!expiresAt || expiresAt > new Date()) return;
      expired = true;
      transaction.update(doc.ref, {
        rejectedDrivers: FieldValue.arrayUnion(data.notifiedDriverId),
        notifiedDriverId: FieldValue.delete(),
        offerExpiresAt: FieldValue.delete(),
        updatedAt: FieldValue.serverTimestamp(),
      });
    });
    if (expired) {
      await logAudit(
          "DRIVER_OFFER_TIMEOUT",
          doc.id,
          "readyForPickup",
          "readyForPickup",
          "Driver offer expired after 45 seconds",
      );
    }
  }));
});

exports.stuckOrderRecovery = onSchedule("every 15 minutes", async () => {
  const oneHourAgo = new Date(Date.now() - STUCK_ORDER_MS);
  const snap = await db.collection("sub_orders")
      .where("status", "in", DISPATCHABLE_STATUSES)
      .limit(500)
      .get();

  const stuck = snap.docs.filter((doc) => {
    const data = doc.data();
    const updatedAt = toDate(data.updatedAt) || toDate(data.createdAt);
    return updatedAt && updatedAt < oneHourAgo && !data.needsAttention;
  });

  if (stuck.length === 0) return;
  const batch = db.batch();
  stuck.forEach((doc) => {
    batch.update(doc.ref, {
      needsAttention: true,
      updatedAt: FieldValue.serverTimestamp(),
    });
  });
  await batch.commit();
  await Promise.all(stuck.map((doc) => logAudit(
      "STUCK_ORDER",
      doc.id,
      doc.data().status,
      doc.data().status,
      "Order stuck for over 60 minutes",
  )));
});

exports.setRole = onCall(async (request) => {
  if (!request.auth || !request.auth.token.admin) {
    throw new HttpsError("permission-denied", "Only admins can set roles.");
  }

  const {uid, role, merchantDocId} = request.data || {};
  const allowedRoles = new Set(["admin", "merchant", "driver"]);
  if (!uid || !allowedRoles.has(role)) {
    throw new HttpsError("invalid-argument", "UID or role is invalid.");
  }
  if (role === "merchant" && !merchantDocId) {
    throw new HttpsError(
        "invalid-argument",
        "merchantDocId is required for merchant roles.",
    );
  }

  const user = await admin.auth().getUser(uid);
  const claims = {...(user.customClaims || {}), [role]: true};
  if (role === "merchant") claims.merchantDocId = merchantDocId;
  await admin.auth().setCustomUserClaims(uid, claims);
  return {ok: true, uid, role};
});

exports.registerDriver = onCall(async (request) => {
  if (!request.auth || !request.auth.token.admin) {
    throw new HttpsError(
        "permission-denied",
        "Driver registration requires admin approval.",
    );
  }
  const {uid, name} = request.data || {};
  if (!uid) {
    throw new HttpsError("invalid-argument", "UID is required.");
  }

  const userRecord = await admin.auth().getUser(uid);
  const claims = {...(userRecord.customClaims || {}), driver: true};
  await admin.auth().setCustomUserClaims(uid, claims);
  await db.collection("drivers").doc(uid).set({
    id: uid,
    email: userRecord.email || "",
    name: String(name || userRecord.displayName || "").trim(),
    photoUrl: userRecord.photoURL || "",
    isOnline: false,
    isAvailable: false,
    lat: 0.0,
    lng: 0.0,
    activeOrders: 0,
    rating: 5.0,
    isApproved: true,
    isBanned: false,
    completedDeliveries: 0,
    totalEarnings: 0,
  }, {merge: true});

  return {ok: true, message: "Driver registered"};
});
