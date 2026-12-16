"use strict";
const fs = require("fs");
const crypto = require("crypto");

const sa = JSON.parse(fs.readFileSync(process.argv[2], "utf8"));
const b64u = (b) => Buffer.from(b).toString("base64").replace(/=+$/, "").replace(/\+/g, "-").replace(/\//g, "_");
const now = Math.floor(Date.now() / 1000);
const header = b64u(JSON.stringify({ alg: "RS256", typ: "JWT" }));
const claims = b64u(
  JSON.stringify({
    iss: sa.client_email,
    scope: "https://www.googleapis.com/auth/cloud-platform https://www.googleapis.com/auth/firebase",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  })
);
const signer = crypto.createSign("RSA-SHA256");
signer.update(`${header}.${claims}`);
const sig = b64u(signer.sign(sa.private_key));
const assertion = `${header}.${claims}.${sig}`;

fetch("https://oauth2.googleapis.com/token", {
  method: "POST",
  headers: { "Content-Type": "application/x-www-form-urlencoded" },
  body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
})
  .then((r) => r.json())
  .then(({ access_token }) => {
    const H = { Authorization: `Bearer ${access_token}`, "Content-Type": "application/json" };
    const tries = [
      ["PUT", "https://identitytoolkit.googleapis.com/admin/v2/projects/talabatk-v3x/config", JSON.stringify({ signIn: { email: { enabled: true, passwordRequired: false } } })],
      ["GET", "https://identitytoolkit.googleapis.com/admin/v2/projects/talabatk-v3x/config"],
    ];
    return Promise.all(
      tries.map(([m, u, b]) =>
        fetch(u, { method: m, headers: H, body: b }).then(async (r) => {
          console.log(m, u, r.status, (await r.text()).slice(0, 300));
        })
      )
    );
  })
  .then(() => process.exit(0))
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });
