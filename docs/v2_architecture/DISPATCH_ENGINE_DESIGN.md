# Dispatch Engine Design (Small City Approach)

## Overview
Unlike standard dispatch systems (e.g. 3km/5km radius search) which fail in smaller cities where absolute distance might not represent the actual best driver, Talabatak uses a **Global Search + Scoring Algorithm** for cities with fewer than 20 concurrent online drivers.

## Dispatch Modes
Managed via Admin Panel:
1. **AUTO**: Fully autonomous dispatch using the Score Algorithm.
2. **MANUAL**: Admin manually assigns drivers to SubOrders.
3. **HYBRID**: System recommends the top 3 drivers, but Admin confirms the dispatch.

## Score Algorithm
When a SubOrder reaches `READY_FOR_PICKUP` (or immediately if auto-dispatched), the system evaluates ALL online and available drivers.

**Score Components:**
- `Distance to Merchant`: The driving distance/time from the driver's current location to the merchant.
- `Distance Merchant to Customer`: The delivery distance.
- `Current Workload`: Number of active orders the driver is currently holding.
- `Rating`: Driver's performance rating.

**Score Formula (Lower is Better):**
```
Score = (DistToMerchant * 1.5) + (DistToCustomer * 1.0) + (Workload * 50) - (Rating * 10)
```
*Note: If only 1 driver is online, the order is immediately dispatched to them regardless of distance to avoid order rot.*

## Transaction Safety
To prevent two drivers from accepting the same order:
- The popup displays to the highest-scoring driver first.
- If accepted, a `Firestore Transaction` is executed:
  ```javascript
  const subOrderRef = db.collection('sub_orders').doc(subOrderId);
  return db.runTransaction((transaction) => {
     const doc = transaction.get(subOrderRef);
     if (doc.data().status !== 'READY_FOR_PICKUP') throw 'Already taken';
     transaction.update(subOrderRef, { status: 'DRIVER_ASSIGNED', driverId: driverId });
  });
  ```
- If rejected or timeout (45s), it pings the next driver.

## Live Tracking
To optimize Firebase costs while maintaining UX:
- **Location Update Interval**: Every 5 seconds (not 1 second).
- **Batching**: Drivers can batch coordinates if offline and sync when reconnected.

## Fallback
If all drivers reject or no drivers are online, the status becomes `DRIVER_UNAVAILABLE`, alerting the Admin to intervene or manually call a backup driver.
