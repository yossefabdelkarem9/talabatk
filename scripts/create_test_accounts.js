/**
 * Unified App mock test accounts (U4).
 *
 * Creates three email/password accounts wired to Firestore docs so every
 * role routes correctly in the shared talabatak app, then seeds one demo
 * catalog (categories + 2 menut items) into the mock merchant storefront.
 *
 * Usage:  node scripts/create_test_accounts.js
 *   (idempotent — safe to re-run; existing users are updated in place)
 */
"use strict";

const path = require("path");

const SERVICE_ACCOUNT = path.join(__dirname, ".secrets", "service_account.json");

const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getAuth } = require("firebase-admin/auth");

initializeApp({ credential: cert(SERVICE_ACCOUNT) });

const db = getFirestore();
const auth = getAuth();

const PASSWORD = "Test@1234";

async function upsertUser({ email, password, name, phone }) {
  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch (e) {
    if (e.code !== "auth/user-not-found") throw e;
    user = await auth.createUser({ email, password, emailVerified: true });
  }
  await auth.setCustomUserClaims(user.uid, { admin: false });
  await auth.updateUser(user.uid, {
    emailVerified: true,
    password,
    displayName: name,
  });
  return user;
}

async function main() {
  const now = FieldValue.serverTimestamp();

  // ── 1) Customer ───────────────────────────────────────────────────────
  const customer = await upsertUser({
    email: "customer@talabatk.app",
    password: PASSWORD,
    name: "عميل تجريبي",
    phone: "+201000000101",
  });
  await db.collection("users").doc(customer.uid).set({
    uid: customer.uid,
    name: "عميل تجريبي",
    phone: "+201000000101",
    email: "customer@talabatk.app",
    role: "customer",
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: now,
    updatedAt: now,
    lastLogin: now,
  }, { merge: true });
  console.log(`✓ customer: customer@talabatk.app (${customer.uid})`);

  // ── 2) Driver (doc id == uid, isDriverActor bridge) ───────────────────
  const driver = await upsertUser({
    email: "driver@talabatk.app",
    password: PASSWORD,
    name: "سائق تجريبي",
    phone: "+201000000102",
  });
  await db.collection("users").doc(driver.uid).set({
    uid: driver.uid,
    name: "سائق تجريبي",
    phone: "+201000000102",
    email: "driver@talabatk.app",
    role: "driver",
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: now,
    updatedAt: now,
    lastLogin: now,
  }, { merge: true });
  await db.collection("drivers").doc(driver.uid).set({
    uid: driver.uid,
    name: "سائق تجريبي",
    phone: "+201000000102",
    email: "driver@talabatk.app",
    lat: 30.05261,
    lng: 31.20111,
    isOnline: true,
    isAvailable: true,
    isApproved: true,
    isBanned: false,
    rating: 5.0,
    completedDeliveries: 0,
    totalEarnings: 0,
    activeOrders: 0,
    createdAt: now,
    updatedAt: now,
  }, { merge: true });
  console.log(`✓ driver: driver@talabatk.app (${driver.uid})`);

  // ── 3) Merchant (merchants/{docId}.ownerUid == uid + storefront) ──────
  const merchant = await upsertUser({
    email: "merchant@talabatk.app",
    password: PASSWORD,
    name: "تاجر تجريبي",
    phone: "+201000000103",
  });
  await db.collection("users").doc(merchant.uid).set({
    uid: merchant.uid,
    name: "تاجر تجريبي",
    phone: "+201000000103",
    email: "merchant@talabatk.app",
    role: "merchant",
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: now,
    updatedAt: now,
    lastLogin: now,
  }, { merge: true });

  // Merchant doc id: deterministic — the merchant's own uid.
  const merchantDocId = merchant.uid;
  await db.collection("merchants").doc(merchantDocId).set({
    ownerUid: merchant.uid,
    storeName: "مطعم طلباتك التجريبي",
    storeType: "cat_koshary",
    phone: "+201000000103",
    email: "merchant@talabatk.app",
    logo: "",
    coverImage: "",
    description: "محل تجريبي لاختبار دورة الطلب الكاملة",
    address: "شارع التحرير، الدقي، الجيزة",
    latitude: 30.05261,
    longitude: 31.20111,
    isApproved: true,
    isActive: true,
    isOpen: true,
    openingHours: "10:00 - 02:00",
    rating: 4.8,
    createdAt: now,
    updatedAt: now,
  }, { merge: true });

  // Storefront browsed by the customer app.
  await db.collection("restaurants").doc(merchantDocId).set({
    name: "مطعم طلباتك التجريبي",
    storeName: "مطعم طلباتك التجريبي",
    description: "محل تجريبي لاختبار دورة الطلب الكاملة",
    logoUrl: "",
    rating: 4.8,
    reviewsCount: 12,
    deliveryFee: 15.0,
    minimumOrder: 30.0,
    estimatedDeliveryMinutes: 30,
    categoryIds: ["cat_koshary"],
    storeType: "cat_koshary",
    isOpen: true,
    isApproved: true,
    latitude: 30.05261,
    longitude: 31.20111,
    address: "شارع التحرير، الدقي، الجيزة",
    createdAt: now,
    updatedAt: now,
  }, { merge: true });

  // Demo menu items under restaurants/{id}/menu_items.
  const menuRef = db
    .collection("restaurants")
    .doc(merchantDocId)
    .collection("menu_items");
  const items = [
    { id: "item_koshary_l", name: "كشري كبير", description: "أرز، عدس، معكرونة، صلصة", price: 60, discountPrice: 50, sortOrder: 1, categoryId: "cat_koshary" },
    { id: "item_sandwich", name: "سندويتش كشري", description: "سندويتش كشري مصرية", price: 25, discountPrice: null, sortOrder: 2, categoryId: "cat_koshary" },
    { id: "item_soda", name: "مشروب غازي", description: "كانة سودا", price: 15, discountPrice: null, sortOrder: 3, categoryId: "cat_drinks" },
  ];
  for (const item of items) {
    const { id, ...rest } = item;
    await menuRef.doc(id).set({
      restaurantId: merchantDocId,
      name: rest.name,
      description: rest.description,
      price: rest.price,
      discountPrice: rest.discountPrice,
      imageUrl: "",
      isAvailable: true,
      sortOrder: rest.sortOrder,
      categoryId: rest.categoryId,
      createdAt: now,
    }, { merge: true });
  }
  console.log(`✓ merchant: merchant@talabatk.app (${merchantDocId}) + 3 menu items`);

  // ── Report ─────────────────────────────────────────────────────────────
  console.log("\n── Mock accounts summary ──────────────────────");
  console.log("password for all: Test@1234");
  console.log("customer@talabatk.app  → role: customer");
  console.log("driver@talabatk.app    → role: driver  (drivers/{uid} seeded)");
  console.log("merchant@talabatk.app  → role: merchant (merchants + storefront seeded)");
  console.log("yossef7744ah@gmail.com → role: admin   (claim admin=true, real account)");
}

main()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error("FAILED:", e);
    process.exit(1);
  });
