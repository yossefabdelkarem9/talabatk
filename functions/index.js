const { onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { setGlobalOptions } = require("firebase-functions/v2");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

setGlobalOptions({ maxInstances: 10, region: "us-central1" });

async function logAudit(action, documentId, previousState, newState, notes) {
  await db.collection("audit_logs").add({
    action,
    documentId,
    previousState,
    newState,
    notes,
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
}

exports.onSubOrderUpdate = onDocumentUpdated("sub_orders/{orderId}", async (event) => {
  const newValue = event.data.after.data();
  const previousValue = event.data.before.data();
  const orderId = event.params.orderId;

  if (newValue.status !== previousValue.status) {
    if (newValue.status === "readyForPickup" || newValue.status === "driverRejected") {
      await runDispatchEngine(orderId, newValue);
    }
    
    if (["cancelled", "rejected", "delivered", "driverUnavailable"].includes(newValue.status)) {
      await logAudit("STATUS_CHANGE", orderId, previousValue.status, newValue.status, "Order lifecycle final state reached");
    }
  }
});

async function runDispatchEngine(orderId, orderData) {
  const merchantLat = orderData.merchantLat || 0;
  const merchantLng = orderData.merchantLng || 0;
  const rejectedDrivers = orderData.rejectedDrivers || [];

  const driversSnap = await db.collection("drivers")
    .where("isOnline", "==", true)
    .where("isAvailable", "==", true)
    .get();

  if (driversSnap.empty) {
    await db.collection("sub_orders").doc(orderId).update({
      status: "driverUnavailable"
    });
    return;
  }

  let bestDriver = null;
  let bestScore = -999999;

  driversSnap.forEach(doc => {
    if (rejectedDrivers.includes(doc.id)) return;

    const d = doc.data();
    const dLat = d.lat || 0;
    const dLng = d.lng || 0;
    const rating = d.rating || 5.0;
    const workload = d.activeOrders || 0;

    // Simple distance approximation (not a real Haversine, but good enough for scoring)
    const distSq = Math.pow(merchantLat - dLat, 2) + Math.pow(merchantLng - dLng, 2);
    const distance = Math.sqrt(distSq);

    // Score = Rating * 10 - distance * 100 - workload * 20
    const score = (rating * 10) - (distance * 100) - (workload * 20);

    if (score > bestScore) {
      bestScore = score;
      bestDriver = doc.id;
    }
  });

  if (bestDriver) {
    await db.collection("sub_orders").doc(orderId).update({
      notifiedDriverId: bestDriver,
      status: "pendingDriverAcceptance"
    });
  } else {
    await db.collection("sub_orders").doc(orderId).update({
      status: "driverUnavailable"
    });
  }
}

exports.stuckOrderRecovery = onSchedule("every 15 minutes", async (event) => {
  const oneHourAgo = new Date(Date.now() - 60 * 60 * 1000);
  const snap = await db.collection("sub_orders")
    .where("status", "in", ["readyForPickup", "driverAssigned", "onTheWayToMerchant", "atMerchant", "pickedUp", "onTheWay"])
    .get();

  const batch = db.batch();
  let count = 0;

  snap.forEach(doc => {
    const data = doc.data();
    const updatedAt = data.updatedAt ? data.updatedAt.toDate() : (data.createdAt ? data.createdAt.toDate() : null);
    if (updatedAt && updatedAt < oneHourAgo && !data.needsAttention) {
      batch.update(doc.ref, { needsAttention: true });
      count++;
      logAudit("STUCK_ORDER", doc.id, data.status, data.status, "Order stuck for over 60 minutes");
    }
  });

  if (count > 0) {
    await batch.commit();
  }
});

exports.setRole = onCall(async (request) => {
  if (!request.auth || !request.auth.token.admin) {
    throw new HttpsError("permission-denied", "Only admins can set roles.");
  }

  const { uid, role } = request.data;
  if (!uid || !role) {
    throw new HttpsError("invalid-argument", "UID and role are required.");
  }

  await admin.auth().setCustomUserClaims(uid, { [role]: true });
  return { message: `Role ${role} assigned to ${uid}` };
});

// Self-service driver registration: sets the `driver` claim and creates
// the drivers/{uid} doc (id = uid). Authenticated callers only.
exports.registerDriver = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in first.");
  }
  const uid = request.auth.uid;
  const name = String(request.data.name || "").trim();

  const userRecord = await admin.auth().getUser(uid);

  const claims = userRecord.customClaims || {};
  if (!claims.driver) {
    await admin.auth().setCustomUserClaims(uid, { driver: true });
  }

  await db
    .collection("drivers")
    .doc(uid)
    .set(
      {
        id: uid,
        email: userRecord.email || "",
        name: name || userRecord.displayName || "",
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
      },
      { merge: true }
    );

  return { ok: true, message: "Driver registered" };
});
