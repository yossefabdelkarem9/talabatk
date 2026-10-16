import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'local_notification_service.dart';

class BackgroundListenerService {
  static StreamSubscription<QuerySnapshot>? _orderSubscription;
  static bool _isInitialized = false;

  static void startListening(String merchantId) {
    if (_isInitialized) return;
    _isInitialized = true;

    // Listen to new sub_orders for this merchant
    _orderSubscription = FirebaseFirestore.instance
        .collection('sub_orders')
        .where('merchantId', isEqualTo: merchantId)
        // We only care about new orders received today to avoid old order spam
        .where('createdAt', isGreaterThanOrEqualTo: DateTime.now().subtract(const Duration(hours: 1)))
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null && (data['status'] == 'orderReceived' || data['status'] == 'pending')) {
            final orderId = change.doc.id.substring(0, 8).toUpperCase();
            LocalNotificationService.showNewOrderNotification(
              id: change.doc.id.hashCode,
              title: 'New Order Received! 🔔',
              body: 'Order #$orderId is waiting for your acceptance.',
            );
          }
        }
      }
    });
  }

  static void stopListening() {
    _orderSubscription?.cancel();
    _isInitialized = false;
  }
}
