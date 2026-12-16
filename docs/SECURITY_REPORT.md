# Security & Data Integrity Report

## Overview
Talabatak implements a defense-in-depth security model using Firebase's server-side rules, strong client-side input validation, and secure authentication flows.

## 1. Firebase Security Rules (Firestore & Storage)
- **Authentication Mandate:** Every read and write operation mandates a valid, authenticated user token (`request.auth != null`).
- **Data Isolation:** Users can only query and mutate their own documents. For example, `allow read, write: if request.auth.uid == userId;` is strictly enforced on `/users/{userId}`, `/addresses/{addressId}`, and `/orders/{orderId}`.
- **Resource Limits:** Cloud Storage rules block uploads larger than 5MB and restrict file types strictly to images (`request.resource.contentType.matches('image/.*')`).
- **System Integrity:** Core tables like `restaurants`, `categories`, and `menuItems` are strictly locked to `read-only` access for standard users.

## 2. Authentication Flow
- **Provider Security:** Integration with Google OAuth delegates credential management to Google’s secure infrastructure. Custom email/password registrations leverage Firebase Auth’s robust PBKDF2 hashing.
- **Email Verification Guard:** Certain core flows are gated behind `email_verified` flags to prevent bot spam and fake accounts.

## 3. Client-Side Defensive Validation
- **Form Sanitization:** All text inputs (e.g., Address details, User Name) use strict `FormValidators` to ensure string lengths and structures are valid before executing an API call.
- **Cart Logic Security:** The Cart Engine defensively checks for negative quantities, out-of-bounds calculations, and enforces the single-restaurant business rule strictly in the Domain layer (`CartEntity`) before saving.

## 4. Server Timestamps
- Order creation logic delegates timestamp generation to Firestore (`FieldValue.serverTimestamp()`) rather than relying on client device clocks, eliminating vulnerabilities related to time-tampering.
