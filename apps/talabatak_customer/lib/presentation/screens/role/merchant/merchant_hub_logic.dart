/// Pure business logic for the merchant module (Unified App).
///
/// Extracted from `merchant_hub_screen.dart` so the dashboard stats, the
/// active/past order split, the Arabic labels and the status ladder are
/// unit-testable without Firebase.
library;

/// Dashboard aggregation over the merchant's sub_orders snapshot.
/// Delivered orders count as revenue (true "today" filtering arrives
/// with Functions/Blaze — kept consistent with the current screen).
({int pending, int preparing, int completed, double todayRevenue})
    computeMerchantStats(Iterable<Map<String, dynamic>> orders) {
  int pending = 0, preparing = 0, completed = 0;
  double todayRevenue = 0.0;

  for (final data in orders) {
    final status = data['status'];
    final total = (data['total'] ?? 0.0).toDouble();

    if (status == 'orderReceived' || status == 'accepted') pending++;
    if (status == 'preparing') preparing++;
    if (status == 'delivered') {
      completed++;
      todayRevenue += total;
    }
  }

  return (
    pending: pending,
    preparing: preparing,
    completed: completed,
    todayRevenue: todayRevenue,
  );
}

/// Orders still in the merchant's hands (shown under "الطلبات النشطة").
bool isActiveOrderStatus(String status) =>
    status != 'delivered' && status != 'cancelled' && status != 'rejected';

/// Arabic label of a sub_order status as shown in the merchant screens.
String merchantStatusAr(String status) => switch (status) {
      'orderReceived' => 'طلب وارد',
      'accepted' => 'مقبول',
      'preparing' => 'قيد التحضير',
      'readyForPickup' => 'جاهز للاستلام',
      'delivered' => 'تم التسليم',
      'cancelled' => 'ملغي',
      'rejected' => 'مرفوض',
      _ => status,
    };

/// Next possible merchant action for `status`.
/// `orderReceived` offers both directions (accept + reject); the rest
/// advance one step. Null for terminal/unknown statuses.
({String acceptLabel, String nextStatus, String? rejectStatus})?
    merchantStageAction(String status) => switch (status) {
          'orderReceived' => (
              acceptLabel: 'قبول',
              nextStatus: 'accepted',
              rejectStatus: 'rejected'
            ),
          'accepted' => (
              acceptLabel: 'بدء التحضير',
              nextStatus: 'preparing',
              rejectStatus: null
            ),
          'preparing' => (
              acceptLabel: 'جاهز للاستلام',
              nextStatus: 'readyForPickup',
              rejectStatus: null
            ),
          _ => null,
        };
