/**
 * Simulation data verifier for talabatk-v3x (U6).
 * Runs the EXACT query shapes the customer app performs, plus doc counts.
 * Exit code 1 if any expectation fails.
 *
 * Usage:  node scripts/verify_seed.js
 */
"use strict";

const path = require("path");

const SERVICE_ACCOUNT = path.join(__dirname, ".secrets", "service_account.json");

const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");

initializeApp({ credential: cert(SERVICE_ACCOUNT) });
const db = getFirestore();

let failures = 0;
function check(label, ok, detail) {
  console.log(`${ok ? "✓" : "✗"} ${label}${detail ? " — " + detail : ""}`);
  if (!ok) failures++;
}

async function count(qs) {
  const snap = await qs.get();
  return snap.size;
}

async function main() {
  // 1) Categories incl supermarket
  const cats = await db.collection("categories").where("isActive", "==", true).get();
  const catIds = new Set(cats.docs.map((d) => d.id));
  check("categories ≥ 11", cats.size >= 11, `${cats.size} docs`);
  check("cat_supermarket exists", catIds.has("cat_supermarket"));

  // 2) Merchants approved (home stream query shape: isApproved == true)
  const approved = await db.collection("merchants").where("isApproved", "==", true).get();
  // 18 restaurants + 4 supermarkets seeded + 3 demo merchants = 25
  check("approved merchants ≥ 24", approved.size >= 24, `${approved.size} docs`);

  let spm = 0;
  for (const d of approved.docs) {
    if (d.get("storeType") === "cat_supermarket") spm++;
  }
  check("supermarkets ≥ 4", spm >= 4, `${spm} supermarkets`);

  // 3) Category filter query shape
  const spmq = await db.collection("merchants")
    .where("isApproved", "==", true)
    .where("storeType", "==", "cat_supermarket").get();
  check("category filter query (supermarket)", spmq.size >= 4, `${spmq.size} docs`);

  // 4) Popular query shape (composite index: isApproved+isOpen → orderBy rating desc)
  try {
    const pop = await db.collection("merchants")
      .where("isApproved", "==", true)
      .where("isOpen", "==", true)
      .orderBy("rating", "desc")
      .limit(10)
      .get();
    check("popular query (composite index)", pop.size >= 10, `top rating: ${pop.docs[0]?.get("rating")}`);
  } catch (e) {
    check("popular query (composite index)", false, e.message.slice(0, 140));
  }

  // 5) Products for a few stores (customer menu path merchants/{id}/products)
  const menuStores = ["mch_r01", "mch_s01"];
  for (const sid of menuStores) {
    const items = await db.collection("merchants").doc(sid).collection("products").get();
    check(`products of ${sid} ≥ 10`, items.size >= 10, `${items.size} items`);
  }

  // 6) Demo accounts docs
  const users = await db.collection("users").get();
  const roles = {};
  users.docs.forEach((d) => {
    const r = d.get("role") || "unknown";
    roles[r] = (roles[r] || 0) + 1;
  });
  console.log("   users by role:", JSON.stringify(roles));
  // 7 demo accounts; admin has claim-only (no users doc — by design)
  check("users ≥ 7", users.size >= 7, `${users.size} docs`);

  const driversOnline = await db.collection("drivers").where("isOnline", "==", true).get();
  check("online drivers ≥ 1", driversOnline.size >= 1, `${driversOnline.size}`);

  const storedMerchants = await db.collection("merchants").where("ownerUid", "!=", "").get();
  check("owned merchants ≥ 3 (demo accounts)", storedMerchants.size >= 3, `${storedMerchants.size}`);

  // 7) Default addresses
  const custUsers = await db.collection("users").where("role", "==", "customer").get();
  for (const u of custUsers.docs) {
    const a = await u.ref.collection("addresses").where("isDefault", "==", true).get();
    check(`customer ${u.get("email")} default address`, a.size >= 1);
  }

  console.log(failures === 0 ? "\nALL VERIFICATIONS PASSED ✅" : `\n${failures} VERIFICATION(S) FAILED ❌`);
  process.exit(failures === 0 ? 0 : 1);
}

main().catch((e) => { console.error(e); process.exit(1); });
