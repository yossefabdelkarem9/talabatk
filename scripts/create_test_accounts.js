/**
 * Unified App simulation accounts (U4 + U6 expansion).
 *
 * Creates email/password accounts wired to Firestore docs so every role
 * routes correctly in the shared talabatk app:
 *
 *   ┌──────┬────────────────────────────┬───────────────────────────────┐
 *   │ role │ email                      │ linked docs                   │
 *   ├──────┼────────────────────────────┼───────────────────────────────┤
 *   │ admin│ yossef7744ah@gmail.com     │ admin claim (real account)    │
 *   │ merch│ merchant@talabatk.app      │ merchants/{uid} كشري + menu   │
 *   │ merch│ merchant2@talabatk.app     │ merchants/{uid} بيتزا + menu  │
 *   │ merch│ merchant.super@talabatk.app│ merchants/{uid} سوبر ماركت    │
 *   │ driv │ driver@talabatk.app        │ drivers/{uid} (online)        │
 *   │ driv │ driver2@talabatk.app       │ drivers/{uid} (offline)       │
 *   │ cust │ customer@talabatk.app      │ users/{uid} + default address │
 *   │ cust │ customer2@talabatk.app     │ users/{uid} + default address │
 *   └──────┴────────────────────────────┴───────────────────────────────┘
 *
 * Password for ALL demo accounts: Test@1234
 * Menu items go to merchants/{id}/products — the path the customer app reads.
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

const { MENU_TEMPLATES } = require("./store_templates");

const PASSWORD = "Test@1234";
const now = () => FieldValue.serverTimestamp();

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

async function seedUserDoc(user, { name, phone, email, role }) {
  await db.collection("users").doc(user.uid).set({
    uid: user.uid,
    name,
    phone,
    email,
    role,
    isActive: true,
    isBlocked: false,
    isEmailVerified: true,
    createdAt: now(),
    updatedAt: now(),
    lastLogin: now(),
  }, { merge: true });
}

async function seedDefaultAddress(user, label, text, lat, lng) {
  await db.collection("users").doc(user.uid).collection("addresses").doc("default_home").set({
    userId: user.uid,
    label,
    addressLine1: text,
    street: text,
    buildingNumber: "12",
    floor: "2",
    apartment: "5",
    city: "الجيزة",
    area: "الدقي",
    landmark: "بجوار مسجد التحرير",
    latitude: lat,
    longitude: lng,
    isDefault: true,
    createdAt: now(),
    updatedAt: now(),
  }, { merge: true });
}

async function seedStore({ user, storeName, storeType, description, items }) {
  const docId = user.uid; // deterministic demo doc id
  await db.collection("merchants").doc(docId).set({
    ownerUid: user.uid,
    storeName,
    storeType,
    phone: user.phoneNumber || "+201000000103",
    email: user.email,
    logo: `https://placehold.co/200x200/FF6B6B/ffffff?text=${encodeURIComponent(storeName)}`,
    coverImage: "",
    description,
    address: "شارع التحرير، الدقي، الجيزة",
    latitude: 30.05261,
    longitude: 31.20111,
    isApproved: true,
    isActive: true,
    isOpen: true,
    openingHours: "10:00 - 02:00",
    rating: 4.8,
    reviewsCount: 12,
    deliveryFee: 15.0,
    minimumOrder: 30.0,
    estimatedDeliveryMinutes: 30,
    createdAt: now(),
    updatedAt: now(),
  }, { merge: true });

  // Storefront mirror (legacy path).
  await db.collection("restaurants").doc(docId).set({
    name: storeName,
    storeName,
    description,
    logoUrl: `https://placehold.co/200x200/FF6B6B/ffffff?text=${encodeURIComponent(storeName)}`,
    rating: 4.8,
    reviewsCount: 12,
    deliveryFee: 15.0,
    minimumOrder: 30.0,
    estimatedDeliveryMinutes: 30,
    categoryIds: [storeType],
    storeType,
    isOpen: true,
    isApproved: true,
    latitude: 30.05261,
    longitude: 31.20111,
    address: "شارع التحرير، الدقي، الجيزة",
    createdAt: now(),
    updatedAt: now(),
  }, { merge: true });

  // Menu items in the canonical path the customer app reads.
  const menuRef = db.collection("merchants").doc(docId).collection("products");
  let i = 0;
  for (const item of items) {
    const [name, description2, price] = item;
    const discount = price > 100 ? Math.round(price * 0.85) : null;
    i++;
    await menuRef.doc(`demo_it_${String(i).padStart(2, "0")}`).set({
      merchantId: docId,
      restaurantId: docId,
      categoryId: storeType,
      category: storeType,
      name,
      description: description2,
      price,
      ...(discount ? { discountPrice: discount } : {}),
      imageUrl: `https://placehold.co/300x300/FF6B6B/ffffff?text=${encodeURIComponent(name)}`,
      isAvailable: true,
      available: true,
      sortOrder: i,
      createdAt: now(),
    }, { merge: true });
  }
  return { docId, itemsCount: items.length };
}

async function seedDriver(user, { name, phone, online }) {
  await db.collection("drivers").doc(user.uid).set({
    uid: user.uid,
    name,
    phone,
    email: user.email,
    lat: 30.05261,
    lng: 31.20111,
    isOnline: online,
    isAvailable: online,
    isApproved: true,
    isBanned: false,
    rating: 5.0,
    completedDeliveries: 0,
    totalEarnings: 0,
    activeOrders: 0,
    createdAt: now(),
    updatedAt: now(),
  }, { merge: true });
}

async function main() {
  const report = [];

  // ── Customers ────────────────────────────────────────────────────────
  const c1 = await upsertUser({
    email: "customer@talabatk.app", password: PASSWORD,
    name: "عميل تجريبي", phone: "+201000000101",
  });
  await seedUserDoc(c1, { name: "عميل تجريبي", phone: "+201000000101", email: "customer@talabatk.app", role: "customer" });
  await seedDefaultAddress(c1, "المنزل", "١٢ شارع التحرير، الدقي، الجيزة", 30.05261, 31.20111);
  report.push(`✓ customer: customer@talabatk.app (${c1.uid}) + عنوان افتراضي`);

  const c2 = await upsertUser({
    email: "customer2@talabatk.app", password: PASSWORD,
    name: "عميل تجريبي اثنان", phone: "+201000000104",
  });
  await seedUserDoc(c2, { name: "عميل تجريبي اثنان", phone: "+201000000104", email: "customer2@talabatk.app", role: "customer" });
  await seedDefaultAddress(c2, "المنزل", "٥ شارع جامعة الدول، المهندسين، الجيزة", 30.08012, 31.21787);
  report.push(`✓ customer: customer2@talabatk.app (${c2.uid}) + عنوان افتراضي`);

  // ── Drivers ──────────────────────────────────────────────────────────
  const d1 = await upsertUser({
    email: "driver@talabatk.app", password: PASSWORD,
    name: "سائق تجريبي", phone: "+201000000102",
  });
  await seedUserDoc(d1, { name: "سائق تجريبي", phone: "+201000000102", email: "driver@talabatk.app", role: "driver" });
  await seedDriver(d1, { name: "سائق تجريبي", phone: "+201000000102", online: true });
  report.push(`✓ driver: driver@talabatk.app (${d1.uid}) — أونلاين`);

  const d2 = await upsertUser({
    email: "driver2@talabatk.app", password: PASSWORD,
    name: "سائق تجريبي اثنان", phone: "+201000000105",
  });
  await seedUserDoc(d2, { name: "سائق تجريبي اثنان", phone: "+201000000105", email: "driver2@talabatk.app", role: "driver" });
  await seedDriver(d2, { name: "سائق تجريبي اثنان", phone: "+201000000105", online: false });
  report.push(`✓ driver: driver2@talabatk.app (${d2.uid}) — أوفلاين`);

  // ── Merchants (3 stores: koshary / pizza / supermarket) ──────────────
  const m1 = await upsertUser({
    email: "merchant@talabatk.app", password: PASSWORD,
    name: "تاجر تجريبي", phone: "+201000000103",
  });
  await seedUserDoc(m1, { name: "تاجر تجريبي", phone: "+201000000103", email: "merchant@talabatk.app", role: "merchant" });
  const s1 = await seedStore({
    user: m1, storeName: "مطعم طلباتك التجريبي", storeType: "cat_koshary",
    description: "محل تجريبي لاختبار دورة الطلب الكاملة",
    items: MENU_TEMPLATES.cat_koshary.slice(0, 6),
  });
  report.push(`✓ merchant: merchant@talabatk.app (${s1.docId}) كشري + ${s1.itemsCount} عناصر`);

  const m2 = await upsertUser({
    email: "merchant2@talabatk.app", password: PASSWORD,
    name: "تاجر تجريبي اثنان", phone: "+201000000106",
  });
  await seedUserDoc(m2, { name: "تاجر تجريبي اثنان", phone: "+201000000106", email: "merchant2@talabatk.app", role: "merchant" });
  const s2 = await seedStore({
    user: m2, storeName: "بيتزا طلباتك التجريبية", storeType: "cat_pizza",
    description: "بيتزا تجريبية لاختبار التصنيفات",
    items: MENU_TEMPLATES.cat_pizza.slice(0, 6),
  });
  report.push(`✓ merchant: merchant2@talabatk.app (${s2.docId}) بيتزا + ${s2.itemsCount} عناصر`);

  const m3 = await upsertUser({
    email: "merchant.super@talabatk.app", password: PASSWORD,
    name: "تاجر سوبر ماركت", phone: "+201000000107",
  });
  await seedUserDoc(m3, { name: "تاجر سوبر ماركت", phone: "+201000000107", email: "merchant.super@talabatk.app", role: "merchant" });
  const s3 = await seedStore({
    user: m3, storeName: "سوبر ماركت طلباتك", storeType: "cat_supermarket",
    description: "سوبر ماركت تجريبي لاختبار البقالة",
    items: MENU_TEMPLATES.cat_supermarket.slice(0, 8),
  });
  report.push(`✓ merchant: merchant.super@talabatk.app (${s3.docId}) سوبر ماركت + ${s3.itemsCount} عناصر`);

  // ── Report ─────────────────────────────────────────────────────────
  console.log("\n── Simulation accounts summary ─────────────────");
  report.forEach((r) => console.log(r));
  console.log("\npassword for ALL demo accounts: Test@1234");
  console.log("admin (real): yossef7744ah@gmail.com — claim admin=true");
}

main()
  .then(() => process.exit(0))
  .catch((e) => {
    console.error("FAILED:", e);
    process.exit(1);
  });
