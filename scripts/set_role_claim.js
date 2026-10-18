/**
 * Sets custom auth claims for a user by email, using the local service
 * account key (no Cloud Functions required — works on the Spark plan).
 *
 * Usage:
 *   node scripts/set_role_claim.js <email> <claim> [value]
 *
 * Examples:
 *   node scripts/set_role_claim.js admin@talabatk.com admin true
 *   node scripts/set_role_claim.js driver@x.com driverDocId drv_123
 *
 * Known claims consumed by firestore.rules / storage.rules:
 *   admin        -> isAdmin()
 *   merchantDocId -> merchantDocId() (merchant app full bridge)
 */
"use strict";

const path = require("path");
const admin = require("firebase-admin");

const KEY_PATH = path.join(__dirname, ".secrets", "service_account.json");

function main() {
  const [, , email, claim, value = "true"] = process.argv;
  if (!email || !claim) {
    console.error("Usage: node scripts/set_role_claim.js <email> <claim> [value]");
    process.exit(2);
  }
  if (!global.__FB_APP__) {
    global.__FB_APP__ = admin.initializeApp({ credential: admin.credential.cert(KEY_PATH), projectId: "talabatk-v3x" });
  }
  const auth = admin.auth();

  auth
    .getUserByEmail(email)
    .then((user) => {
      const claims = { ...(user.customClaims || {}) };
      claims[claim] = value === "true" ? true : value === "false" ? false : value;
      return auth.setCustomUserClaims(user.uid, claims).then(() => {
        console.log(`OK  ${email}  claims=${JSON.stringify(claims)}`);
        process.exit(0);
      });
    })
    .catch((e) => {
      console.error(`FAILED ${email}: ${e.code || ""} ${e.message}`);
      process.exit(1);
    });
}

main();
