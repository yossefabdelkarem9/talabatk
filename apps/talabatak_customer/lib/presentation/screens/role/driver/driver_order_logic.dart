/// Pure business logic for the driver module (Unified App).
///
/// Extracted from `driver_orders_screen.dart` so the offer filter, the
/// fallback dispatch scoring, the status ladder and the Arabic labels are
/// unit-testable without Firebase.
library;

/// BRIDGE queue filter: an offer is visible to `driverId` when the sub_order
/// is still unclaimed, no other driver was notified (or it is us), and we
/// have not been rejected before.
bool isOfferForDriver(Map<String, dynamic> data, String driverId) {
  final driverIdVal = data['driverId'];
  if (driverIdVal != null) return false;
  final notified = data['notifiedDriverId'];
  if (notified != null && notified != driverId) return false;
  final rejected = List<String>.from(data['rejectedDrivers'] ?? const []);
  return !rejected.contains(driverId);
}

/// Fallback dispatch scoring (Spark bridge until Functions/Blaze).
///
/// score = rating*10 - distanceSquared*1000 - activeOrders*20.
/// Iteration order breaks ties (first with the highest score wins).
String? pickBestDriver({
  required Map<String, dynamic> orderData,
  required Map<String, Map<String, dynamic>> candidateDrivers,
}) {
  final merchantLat = (orderData['merchantLat'] ?? 0.0).toDouble();
  final merchantLng = (orderData['merchantLng'] ?? 0.0).toDouble();
  final rejected = List<String>.from(orderData['rejectedDrivers'] ?? const []);

  String? bestDriver;
  double bestScore = -999999;

  candidateDrivers.forEach((docId, data) {
    if (rejected.contains(docId)) return;

    final dLat = (data['lat'] ?? 0.0).toDouble();
    final dLng = (data['lng'] ?? 0.0).toDouble();
    final rating = (data['rating'] ?? 5.0).toDouble();
    final workload = (data['activeOrders'] ?? 0).toInt();

    final distSq = (merchantLat - dLat) * (merchantLat - dLat) +
        (merchantLng - dLng) * (merchantLng - dLng);
    final score = (rating * 10) - (distSq * 1000) - (workload * 20);

    if (score > bestScore) {
      bestScore = score;
      bestDriver = docId;
    }
  });

  return bestDriver;
}

/// Arabic label of a sub_order status as shown in the driver screens.
String driverStatusAr(String status) => switch (status) {
      'driverAssigned' => 'تم التعيين',
      'onTheWayToMerchant' => 'في الطريق للمحل',
      'atMerchant' => 'وصل المحل',
      'pickedUp' => 'تم الاستلام',
      'onTheWay' => 'في الطريق للعميل',
      'arrived' => 'وصل العميل',
      'delivered' => 'تم التسليم',
      _ => status,
    };

/// The next staged action available to the driver for `status`
/// (label shown on the button + status to write). Null for terminal/unknown.
({String label, String nextStatus})? driverStageAction(String status) =>
    switch (status) {
      'driverAssigned' => (label: 'في الطريق للمحل', nextStatus: 'onTheWayToMerchant'),
      'onTheWayToMerchant' => (label: 'وصلت للمحل', nextStatus: 'atMerchant'),
      'atMerchant' => (label: 'استلمت الطلب', nextStatus: 'pickedUp'),
      'pickedUp' => (label: 'في الطريق للعميل', nextStatus: 'onTheWay'),
      'onTheWay' => (label: 'وصلت للعميل', nextStatus: 'arrived'),
      'arrived' => (label: 'تم التسليم', nextStatus: 'delivered'),
      _ => null,
    };

/// Active delivery statuses for the driver's "my orders" stream.
const driverActiveStatuses = <String>[
  'driverAssigned',
  'onTheWayToMerchant',
  'atMerchant',
  'pickedUp',
  'onTheWay',
  'arrived',
];
