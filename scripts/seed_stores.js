/**
 * Store seeder for talabatk-v3x (U6) — writes the ACTUAL data model the
 * customer app reads:
 *   • stores  → merchants/          (isApproved + storeType + storefront fields)
 *   • items   → merchants/{id}/products   (MenuItemRepositoryImpl's path)
 *   • mirror  → restaurants/{id}          (legacy storefront, keeps old paths coherent)
 *
 * Adds the "سوبر ماركت" category + 4 supermarkets + 18 restaurants.
 * Run AFTER seeding categories-less? It also upserts all 11 categories.
 *
 * Usage:  node scripts/seed_stores.js [--dry]
 */
"use strict";

const path = require("path");

const SERVICE_ACCOUNT = path.join(__dirname, ".secrets", "service_account.json");

const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp({ credential: cert(SERVICE_ACCOUNT) });
const db = getFirestore();

const { MENU_TEMPLATES, CATEGORIES, RESTAURANTS, SUPERMARKETS, AREAS } = require("./store_templates");

const DRY = process.argv.includes("--dry");
const now = () => FieldValue.serverTimestamp();

// ── Builders ─────────────────────────────────────────────────────────

function merchantDoc({ id, storeName, storeType, description, rating, reviewsCount,
  deliveryFee, minimumOrder, estMinutes, isOpen, lat, lng, address, openingHours }) {
  return {
    ownerUid: "",
    storeName,
    storeType,
    phone: "+201000000000",
    email: "",
    logo: `https://placehold.co/200x200/FF6B6B/ffffff?text=${encodeURIComponent(storeName)}`,
    coverImage: "",
    description,
    address,
    latitude: lat,
    longitude: lng,
    isApproved: true,
    isActive: true,
    isOpen,
    openingHours,
    rating,
    // customer storefront extras (RestaurantModel fields)
    reviewsCount,
    deliveryFee,
    minimumOrder,
    estimatedDeliveryMinutes: estMinutes,
    createdAt: now(),
    updatedAt: now(),
  };
}

function storefrontMirror(m, id) {
  // Legacy mirror at restaurants/{id} (name/categoryIds naming scheme).
  return {
    name: m.storeName,
    description: m.description,
    logoUrl: m.logo,
    rating: m.rating,
    reviewsCount: m.reviewsCount,
    deliveryFee: m.deliveryFee,
    minimumOrder: m.minimumOrder,
    estimatedDeliveryMinutes: m.estimatedDeliveryMinutes,
    categoryIds: [m.storeType],
    storeType: m.storeType,
    isApproved: true,
    isOpen: m.isOpen,
    latitude: m.latitude,
    longitude: m.longitude,
    address: m.address,
    createdAt: now(),
    updatedAt: now(),
  };
}

function productsFor(storeId, categoryId, itemsCount, prefix) {
  const tpl = MENU_TEMPLATES[categoryId] || MENU_TEMPLATES.cat_pizza;
  return tpl.slice(0, itemsCount).map(([name, description, price], idx) => {
    const discount = price > 100 ? Math.round(price * 0.85) : null;
    return {
      id: `${prefix}_it_${String(idx + 1).padStart(2, "0")}`,
      item: {
        merchantId: storeId,
        restaurantId: storeId,
        categoryId,
        category: categoryId, // MenuItemModel.fromFirestore prefers 'category'
        name,
        description,
        price,
        ...(discount ? { discountPrice: discount } : {}),
        imageUrl: `https://placehold.co/300x300/FF6B6B/ffffff?text=${encodeURIComponent(name)}`,
        isAvailable: true,
        available: true,
        sortOrder: idx + 1,
        createdAt: now(),
      },
    };
  });
}

// ── Main ─────────────────────────────────────────────────────────────

async function main() {
  const batch = db.batch();
  const summary = { categories: 0, merchants: 0, restaurantsMirror: 0, products: 0 };

  // 1) Categories (incl. سوبر ماركت)
  for (const c of CATEGORIES) {
    const { id, ...rest } = c;
    batch.set(db.collection("categories").doc(id), {
      name: rest.name, icon: rest.icon, sortOrder: rest.sortOrder, isActive: rest.isActive,
      updatedAt: now(),
    }, { merge: true });
    summary.categories++;
  }

  let n = 0;
  // 2) Restaurants (18)
  RESTAURANTS.forEach(([name, description, baseRating, categoryId], i) => {
    n++;
    const id = `mch_r${String(i + 1).padStart(2, "0")}`;
    const rating = Math.min(5, Math.max(3.5, baseRating * 100) / 100);
    const m = merchantDoc({
      id, storeName: name, storeType: categoryId, description,
      rating: baseRating, reviewsCount: 80 + i * 17,
      deliveryFee: 10 + (i % 5) * 5, minimumOrder: 30 + (i % 4) * 20,
      estMinutes: 20 + (i % 30), isOpen: i % 4 !== 0,
      lat: 30.0444 + (i % 10) * 0.001, lng: 31.2357 + (i % 10) * 0.001,
      address: AREAS[i % AREAS.length], openingHours: "10:00 - 02:00",
    });
    batch.set(db.collection("merchants").doc(id), m, { merge: true });
    summary.merchants++;
    batch.set(db.collection("restaurants").doc(id), storefrontMirror(m, id), { merge: true });
    summary.restaurantsMirror++;

    const items = productsFor(id, categoryId, 15, `r${i + 1}`);
    for (const { id: itemId, item } of items) {
      batch.set(db.collection("merchants").doc(id).collection("products").doc(itemId), item, { merge: true });
      summary.products++;
    }
  });

  // 3) Supermarkets (4)
  SUPERMARKETS.forEach(([name, description, baseRating, area], i) => {
    const id = `mch_s${String(i + 1).padStart(2, "0")}`;
    const m = merchantDoc({
      id, storeName: name, storeType: "cat_supermarket", description,
      rating: baseRating, reviewsCount: 120 + i * 23,
      deliveryFee: 15, minimumOrder: 50,
      estMinutes: 25 + i * 5, isOpen: true,
      lat: 30.06 + i * 0.004, lng: 31.24 + i * 0.003,
      address: area, openingHours: "08:00 - 03:00",
    });
    batch.set(db.collection("merchants").doc(id), m, { merge: true });
    summary.merchants++;
    batch.set(db.collection("restaurants").doc(id), storefrontMirror(m, id), { merge: true });
    summary.restaurantsMirror++;

    const items = productsFor(id, "cat_supermarket", 27, `s${i + 1}`);
    for (const { id: itemId, item } of items) {
      batch.set(db.collection("merchants").doc(id).collection("products").doc(itemId), item, { merge: true });
      summary.products++;
    }
  });

  console.log(`Queue: ${summary.categories} categories, ${summary.merchants} merchants, ` +
    `${summary.restaurantsMirror} storefront mirrors, ${summary.products} products`);

  if (DRY) {
    console.log("DRY RUN — nothing written.");
    return;
  }

  await batch.commit();
  console.log("Seed stores done ✅");
}

main()
  .then(() => process.exit(0))
  .catch((e) => { console.error("FAILED:", e); process.exit(1); });
