# Order Lifecycle Architecture

## Flow Breakdown

### 1. Customer Checkout
- **Action**: User clicks "Confirm Order".
- **Result**: System creates `Order` (parent) and `SubOrder`(s) for each distinct merchant.
- **Initial Status**: `ORDER_RECEIVED`
- **Customer View**: "✅ تم استلام طلبك" (Order Received).

### 2. Merchant Acceptance
- **Action**: Merchant App rings. Store owner views the `SubOrder`.
- **Options**:
  - `Accept`: Status -> `ACCEPTED`. Customer View -> "تم قبول الطلب"
  - `Reject`: Status -> `REJECTED`. Automatic refund for this specific SubOrder. Customer View -> "المتجر غير قادر على تنفيذ الطلب"
- **During Prep**: Merchant clicks "Preparing". Status -> `PREPARING`. Customer View -> "جاري تجهيز طلبك"
- **Finish Prep**: Merchant clicks "Ready for Pickup". Status -> `READY_FOR_PICKUP`.
- **Trigger**: Dispatch Engine wakes up.

### 3. Driver Dispatch
- **Engine Logic**: Searches all online drivers, computes scores based on (Merchant Dist + Cust Dist + Workload - Rating).
- **Driver View**: Popup displays full route details, distances, expected time, and payout.
- **Options**:
  - `Accept`: Firestore Transaction locks the order. Status -> `DRIVER_ASSIGNED`. Customer View -> "تم تعيين سائق" (Shows Driver Info).
  - `Reject`: Engine pings the next best driver.

### 4. Delivery Process
- **Action**: Driver begins navigation to store. Status -> `ON_THE_WAY_TO_MERCHANT`. Customer View -> "السائق في طريقه لاستلام الطلب"
- **Action**: Driver arrives at store. Status -> `AT_MERCHANT`.
- **Action**: Driver receives food. Status -> `PICKED_UP`. Customer View -> "تم الاستلام من المتجر".
- **Live Tracking**: Starts now. GPS updates every 5 seconds.
- **Action**: Driver navigates to customer. Status -> `ON_THE_WAY`. Customer View -> "السائق في الطريق إليك" (With live map).
- **Action**: Handover complete. Status -> `DELIVERED`. Customer View -> "تم تسليم الطلب بنجاح".

### Order Status Dictionary
```dart
enum OrderStatus {
  orderReceived,
  accepted,
  preparing,
  readyForPickup,
  driverAssigned,
  onTheWayToMerchant,
  atMerchant,
  pickedUp,
  onTheWay,
  delivered,
  cancelled,
  rejected,
  driverUnavailable,
}
```
