import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'local_notification_service.dart';

class BackgroundListenerService {
  static StreamSubscription<QuerySnapshot>? _assignmentSubscription;
  static bool _isInitialized = false;

  static void startListening(String driverId) {
    if (_isInitialized) return;
    _isInitialized = true;

    // Listen to notified-driver assignments for this driver.
    // Status stays readyForPickup during claim/reject cycle.
    _assignmentSubscription = FirebaseFirestore.instance
        .collection('sub_orders')
        .where('notifiedDriverId', isEqualTo: driverId)
        .where('status', isEqualTo: 'readyForPickup')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added || change.type == DocumentChangeType.modified) {
          final data = change.doc.data();
          if (data != null && data['status'] == 'readyForPickup') {
            final orderId = change.doc.id.substring(0, 8).toUpperCase();
            LocalNotificationService.showNewAssignmentNotification(
              id: change.doc.id.hashCode,
              title: 'New Delivery Assigned! 🛵',
              body: 'You have a new pickup request for Order #$orderId.',
            );
          }
        }
      }
    });
  }

  static void stopListening() {
    _assignmentSubscription?.cancel();
    _isInitialized = false;
  }
}
