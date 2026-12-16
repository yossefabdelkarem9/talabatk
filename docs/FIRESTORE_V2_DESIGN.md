# Firestore Schema Design V2

Designed to scale to 100,000+ daily active users seamlessly.

## 1. Top-Level Collections & Subcollections

### `users` (Global Identities)
```json
{
  "uid": "string",
  "name": "string",
  "phone": "string",
  "email": "string",
  "role": "string (customer | merchant | driver | admin)",
  "createdAt": "timestamp"
}
```

### `merchants` (The Business)
```json
{
  "merchantId": "string",
  "ownerId": "string (references users.uid)",
  "name": "string",
  "type": "string (restaurant | supermarket | pharmacy | bakery | coffee | flowers | pets | grocery)",
  "phone": "string",
  "email": "string",
  "address": "map",
  "logo": "string",
  "coverImage": "string",
  "isOpen": "boolean",
  "rating": "number",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### `products` (Catalog - Flattened for global search)
```json
{
  "productId": "string",
  "merchantId": "string",
  "name": "string",
  "description": "string",
  "price": "number",
  "discountPrice": "number",
  "images": ["string"],
  "category": "string",
  "stock": "number",
  "isAvailable": "boolean"
}
```

### `orders` (The Parent Checkout Session)
```json
{
  "orderId": "string",
  "customerId": "string",
  "grandTotal": "number",
  "paymentMethod": "string",
  "paymentStatus": "string",
  "createdAt": "timestamp"
}
```

### `sub_orders` (The split orders directed to merchants/drivers)
```json
{
  "subOrderId": "string",
  "orderId": "string (parent)",
  "merchantId": "string",
  "customerId": "string",
  "driverId": "string (nullable)",
  "status": "string (Pending | Accepted | Rejected | Preparing | ReadyForPickup | Assigned | PickedUp | OnTheWay | Delivered)",
  "items": [
    {
      "productId": "string",
      "quantity": "number",
      "price": "number"
    }
  ],
  "totals": {
    "subtotal": "number",
    "deliveryFee": "number",
    "tax": "number"
  },
  "timestamps": {
    "created": "timestamp",
    "accepted": "timestamp",
    "ready": "timestamp",
    "delivered": "timestamp"
  }
}
```

### `active_drivers` (Volatile - For Dispatching)
```json
{
  "driverId": "string",
  "isOnline": "boolean",
  "isAvailable": "boolean",
  "currentLocation": "GeoPoint",
  "geohash": "string",
  "lastUpdate": "timestamp"
}
```

## 2. Required Indexes
To satisfy complex dashboard and dispatch queries, the following composite indexes must be defined in `firestore.indexes.json`:
- `sub_orders`: `merchantId` (ASC), `status` (ASC), `timestamps.created` (DESC)
- `active_drivers`: `isAvailable` (ASC), `geohash` (ASC)
- `products`: `merchantId` (ASC), `isAvailable` (ASC)

## 3. Security Rules Blueprint
Permissions leverage Custom Claims embedded in the JWT (`request.auth.token.role`).
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    function hasRole(role) { return request.auth.token.role == role; }
    
    match /sub_orders/{orderId} {
      allow read: if request.auth.uid == resource.data.customerId || 
                     (hasRole('merchant') && request.auth.token.merchantId == resource.data.merchantId) || 
                     (hasRole('driver') && request.auth.uid == resource.data.driverId) ||
                     hasRole('admin');
      
      // Drivers can only update status if they own the order
      allow update: if hasRole('driver') && request.auth.uid == resource.data.driverId && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status', 'timestamps']);
    }
  }
}
```
