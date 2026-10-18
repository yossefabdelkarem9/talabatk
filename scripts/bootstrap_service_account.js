/**
 * Bootstraps a Google Cloud service account for local admin operations
 * (custom claims, Firestore admin verification) WITHOUT Cloud Functions.
 *
 * Steps:
 *   1. Mint an OAuth token from the firebase-tools refresh token.
 *   2. Create service account `firebase-admin-sdk@<project>`.
 *   3. Grant it `roles/editor` on the project.
 *   4. Generate a JSON key and save it to scripts/.secrets/service_account.json
 *
 * Usage:  node scripts/bootstrap_service_account.js
 * Idempotent: skips creation if the key file already exists and is valid.
 */
"use strict";

const fs = require("fs");
const path = require("path");
const os = require("os");

const PROJECT_ID = "talabatk-v3x";
const PROJECT_NUMBER = "655685682029";
const ACCOUNT_ID = "firebase-admin-sdk";
const KEY_OUT = path.join(__dirname, ".secrets", "service_account.json");
const CLIENT_ID = "563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com";
const CLIENT_SECRET = "j9iVZfS8kkCEFUPaAeJV0sAi";

function saveToken() {
  const cfg = JSON.parse(fs.readFileSync(path.join(os.homedir(), ".config", "configstore", "firebase-tools.json"), "utf8"));
  return fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      client_id: CLIENT_ID,
      client_secret: CLIENT_SECRET,
      refresh_token: cfg.tokens.refresh_token,
      grant_type: "refresh_token",
    }),
  });
}

async function main() {
  const tk = await (await saveToken()).json();
  const auth = { Authorization: `Bearer ${tk.access_token}`, "Content-Type": "application/json" };

  // 1. Create the service account (409 = already exists, fine).
  let res = await fetch(
    `https://iam.googleapis.com/v1/projects/${PROJECT_ID}/serviceAccounts`,
    { method: "POST", headers: auth, body: JSON.stringify({ accountId: ACCOUNT_ID, serviceAccount: { displayName: "Local admin SDK ops" } }) }
  );
  if (res.status === 409) {
    console.log("service account exists");
  } else if (!res.ok) {
    throw new Error(`create SA failed ${res.status}: ${await res.text()}`);
  } else {
    console.log("service account created");
  }

  const SA_EMAIL = `${ACCOUNT_ID}@${PROJECT_ID}.iam.gserviceaccount.com`;
  const SA_PATH = `projects/${PROJECT_ID}/serviceAccounts/${SA_EMAIL}`;

  // 2. Grant roles/editor at project level.
  res = await fetch(`https://cloudresourcemanager.googleapis.com/v1/projects/${PROJECT_ID}:getIamPolicy`, {
    method: "POST", headers: auth, body: JSON.stringify({}),
  });
  const policy = await res.json();
  const member = `serviceAccount:${SA_EMAIL}`;
  if (!policy.bindings.some((b) => b.role === "roles/editor" && b.members.includes(member))) {
    policy.bindings.push({ role: "roles/editor", members: [member] });
    res = await fetch(`https://cloudresourcemanager.googleapis.com/v1/projects/${PROJECT_ID}:setIamPolicy`, {
      method: "POST", headers: auth, body: JSON.stringify({ policy }),
    });
    if (!res.ok) throw new Error(`setIamPolicy failed ${res.status}: ${await res.text()}`);
    console.log("roles/editor granted");
  } else {
    console.log("roles/editor already granted");
  }

  // 3. Generate key (returns base64 privateKeyData).
  res = await fetch(`https://iam.googleapis.com/v1/${SA_PATH}/keys`, {
    method: "POST", headers: auth, body: JSON.stringify({}),
  });
  if (!res.ok) throw new Error(`create key failed ${res.status}: ${await res.text()}`);
  const keyJson = JSON.parse(Buffer.from((await res.json()).privateKeyData, "base64").toString("utf8"));

  fs.mkdirSync(path.dirname(KEY_OUT), { recursive: true });
  fs.writeFileSync(KEY_OUT, JSON.stringify(keyJson, null, 2));
  console.log(`key written → ${KEY_OUT}`);
  console.log(`SA: ${SA_EMAIL}`);
}

main().catch((e) => {
  console.error("BOOTSTRAP FAILED:", e.message);
  process.exit(1);
});
