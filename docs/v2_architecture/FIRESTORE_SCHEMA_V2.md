# Firestore Schema V2

To support the massive scale of the marketplace, including multi-merchant cart splits, driver dispatch, and granular access control, the database schema is highly denormalized and structured for shallow, indexed queries.

## 1. Top-Level Collections

### `users`
Profiles for Customers, Drivers, and Merchant Staff.
```json
{
  "uid": "string",
  "name": "string",
  "phone": "string",
  "email": "string",
  "role": "string (CUSTOMER | MERCHANT_OWNER | MERCHANT_STAFF | DRIVER | ADMIN)",
  "createdAt": "timestamp",
  "isActive": "boolean"
}
```

### `merchants`
The root entity for a business.
```json
{
  "merchantId": "string",
  "name": "string",
  "logoUrl": "string",
  "coverUrl": "string",
  "type": "string (RESTAURANT | PHARMACY | SUPERMARKET)",
  "ownerUid": "string",
  "commissionRate": "number",
  "status": "string (ACTIVE | SUSPENDED | PENDING)",
  "globalRating": "number"
}
```

### `branches` (Sub-collection under `merchants/{merchantId}/`)
```json
{
  "branchId": "string",
  "name": "string",
  "location": "GeoPoint",
  "geohash": "string",
  "address": "map",
  "deliveryRadiusKm": "number",
  "isOpen": "boolean",
  "operatingHours": "map"
}
```

### `products`
Flattened collection for fast global searching (e.g., Algolia indexing).
```json
{
  "productId": "string",
  "merchantId": "string",
  "branchIds": ["array of strings"],
  "name": "string",
  "description": "string",
  "price": "number",
  "discountPrice": "number",
  "category": "string",
  "isActive": "boolean",
  "inStock": "boolean"
}
```

### `orders`
The master order created by the customer checkout.
```json
{
  "orderId": "string",
  "customerUid": "string",
  "totalAmount": "number",
  "paymentMethod": "string",
  "paymentStatus": "string",
  "createdAt": "timestamp",
  "status": "string (PROCESSING | COMPLETED | CANCELLED)"
}
```

### `sub_orders` (The split orders for each merchant)
Crucial for multi-merchant carts. An `order` generates multiple `sub_orders`.
```json
{
  "subOrderId": "string",
  "parentOrderId": "string",
  "customerUid": "string",
  "merchantId": "string",
  "branchId": "string",
  "driverUid": "string (nullable)",
  "status": "string (PENDING | ACCEPTED | PREPARING | READY | DISPATCHED | DELIVERED)",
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
    "merchantCommission": "number"
  },
  "timestamps": {
    "created": "timestamp",
    "accepted": "timestamp",
    "ready": "timestamp",
    "delivered": "timestamp"
  }
}
```

### `active_drivers`
A volatile collection specifically for dispatch queries. Tracks drivers currently online.
```json
{
  "driverUid": "string",
  "currentLocation": "GeoPoint",
  "geohash": "string",
  "status": "string (AVAILABLE | BUSY | OFFLINE)",
  "vehicleType": "string",
  "lastUpdatedAt": "timestamp"
}
```

## 2. Key Architectural Decisions
1. **Separation of Orders and Sub-Orders**: Resolves the multi-merchant cart requirement. A user pays once for an `Order`, but Merchants and Drivers only interact with `Sub-Orders`.
2. **Geohashing**: Standard GeoPoints are insufficient for radius queries in Firestore. We will store Geohashes (e.g., using `geoflutterfire2` or native Firestore geo capabilities) to allow range queries for driver dispatch and branch discovery.
3. **Data Duplication**: Merchant name/logo will be duplicated into `sub_orders` to prevent extra reads when the customer views their order history.
