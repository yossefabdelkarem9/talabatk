# Role Matrix & Access Control

Talabatak V2 strictly defines 5 distinct roles. Permissions are enforced via Firebase Custom Claims attached to the Auth Token, combined with Firestore Security Rules.

## 1. The Roles

| Role | Firebase Custom Claim | Description | Assigned Application |
| :--- | :--- | :--- | :--- |
| **Customer** | `role: 'customer'` | End-user placing orders. Default role upon standard registration. | Customer App |
| **Merchant Owner** | `role: 'merchant_owner'` | Root owner of a business entity. Can view financials and manage staff. | Merchant App (Tablet/Web) |
| **Merchant Staff** | `role: 'merchant_staff'` | Branch manager/worker. Can only accept/prepare orders for a specific branch. | Merchant App (Mobile/Tablet) |
| **Driver** | `role: 'driver'` | Logistics partner. Can view and accept dispatch requests. | Driver App |
| **Admin** | `role: 'admin'` | Platform administrators managing the ecosystem. | Admin Dashboard (Web) |

## 2. Authentication & Authorization Flow

1. **Registration**: 
   - Customers register freely.
   - Merchants and Drivers register via application forms but remain in a `PENDING` state.
2. **Approval**: 
   - An Admin reviews Merchant/Driver applications on the Admin Dashboard.
   - Upon approval, a Firebase Cloud Function triggers `admin.auth().setCustomUserClaims(uid, {role: 'driver'})`.
3. **Session Refresh**:
   - The client application forces a token refresh to retrieve the new claim.
   - Route guards (`GoRouter` redirects) automatically map the user into their respective application UI.

## 3. Firestore Security Rules Blueprint

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Functions
    function isCustomer() { return request.auth.token.role == 'customer'; }
    function isDriver() { return request.auth.token.role == 'driver'; }
    function isMerchantOwner() { return request.auth.token.role == 'merchant_owner'; }
    function isAdmin() { return request.auth.token.role == 'admin'; }

    // Sub-Orders Rule Example
    match /sub_orders/{orderId} {
      // Customer can read their own order
      allow read: if isCustomer() && resource.data.customerUid == request.auth.uid;
      // Driver can read orders assigned to them
      allow read: if isDriver() && resource.data.driverUid == request.auth.uid;
      // Merchant can read orders for their branch
      allow read: if isMerchantOwner() && resource.data.merchantId == request.auth.token.merchantId;
      // Drivers can update order status to DELIVERED
      allow update: if isDriver() && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status', 'timestamps']);
    }
  }
}
```

## 4. Separation of Concerns
By binding roles to Custom Claims rather than database lookups:
1. **Cost Efficiency**: Zero extra Firestore reads to determine a user's permission level.
2. **Security**: Claims cannot be spoofed by the client SDK.
3. **Speed**: UI routing guards execute synchronously.
