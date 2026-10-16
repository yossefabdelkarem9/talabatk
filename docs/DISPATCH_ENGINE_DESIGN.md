# Dispatch Engine Design

The Driver Assignment Service is the logistical backbone of the marketplace. When a merchant marks an order as `ReadyForPickup` (or `Preparing` depending on ETA), the system must instantly match the order with the optimal driver.

## 1. Recommendation: Firebase Cloud Functions (Gen 2) vs Cloud Run
**Recommendation:** **Firebase Cloud Functions (Gen 2)**.
*Reasoning*: Gen 2 functions are built on top of Cloud Run, offering the same concurrent request limits (up to 1,000 concurrent requests per instance) but with native, seamless triggers for Firestore events (`onDocumentUpdated`). This drastically simplifies the architecture compared to maintaining an independent Cloud Run Docker image while still scaling beautifully to 100,000+ users.

## 2. Assignment Algorithm

The algorithm triggers when a `sub_order` status changes to `ReadyForPickup`.

### Step 1: Geo-Query (Geohashing)
- Extract the `merchantId` location.
- Query the `active_drivers` collection where `isOnline == true` AND `isAvailable == true` within a **3 km radius** (using Geohash prefixes).

### Step 2: Scoring Engine
Calculate a score for every driver in the result set based on:
1. **Distance**: Primary weighting.
2. **Vehicle Type**: Does the order size require a car? (e.g., supermarket vs coffee).
3. **Rating**: Drivers with > 4.5 stars get a minor priority bump.

### Step 3: Round Robin Ping
The highest-scoring driver is pinged.
- A transient document is created in `driver_pings/{driverId}`.
- The Driver App triggers a loud auditory ring.

## 3. Retries, Timeouts, and Fallbacks

### Timeout
- The driver has **30 seconds** to press "Accept".
- If the 30-second timer expires, a scheduled Cloud Task deletes the ping.

### Rejection / Timeout Handling
- If the ping is deleted or the driver presses "Reject", the driver is marked locally as "Skipped" for this specific `sub_order`.
- The engine instantly pings the **next highest-scoring driver** in the list.

### Fallback (Radius Expansion)
If the entire list of drivers in the 3 km radius rejects or times out:
- The algorithm expands the search radius to **5 km**, then **8 km**.
- If no drivers are found after 3 expansion attempts, the order status changes to `DriverUnavailable` and an alert is flagged on the Admin Dashboard for manual intervention or customer refund.

## 4. Concurrency & Race Conditions
- Driver Acceptance uses a **Firestore Transaction**.
- It verifies that `sub_orders/{id}.driverId` is still `null` before writing the driver's ID. If two drivers accept simultaneously (edge case), the transaction ensures only the first receives the order.
