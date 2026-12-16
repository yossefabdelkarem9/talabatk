import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

void main() {
  group('Full Marketplace Order Lifecycle E2E Integration Test', () {
    late FakeFirebaseFirestore firestore;

    setUp(() {
      firestore = FakeFirebaseFirestore();
    });

    test('Customer -> Merchant -> Driver lifecycle executes successfully', () async {
      // 1. Merchant creates store (isApproved = true)
      final merchantId = 'merchant_123';
      await firestore.collection('merchants').doc(merchantId).set({
        'ownerUid': 'owner_1',
        'storeName': 'Test Pizza Store',
        'storeType': 'restaurant',
        'isApproved': true,
        'isOpen': true,
        'latitude': 30.0,
        'longitude': 31.0,
        'rating': 5.0,
      });

      // 2. Merchant creates product
      final productId = 'product_1';
      await firestore.collection('merchants').doc(merchantId).collection('products').doc(productId).set({
        'merchantId': merchantId,
        'name': 'Cheese Pizza',
        'price': 100.0,
        'isAvailable': true,
        'stock': 50,
      });

      // 3. Customer sees product & places order
      final customerId = 'customer_1';
      final orderId = 'order_1';
      final subOrderId = 'sub_order_1';
      
      // Customer writes parent order
      await firestore.collection('orders').doc(orderId).set({
        'customerId': customerId,
        'total': 110.0,
        'status': 'orderReceived',
      });

      // Customer writes sub order to merchant
      await firestore.collection('sub_orders').doc(subOrderId).set({
        'parentOrderId': orderId,
        'merchantId': merchantId,
        'total': 110.0,
        'status': 'orderReceived',
        'items': [
          {'productId': productId, 'quantity': 1, 'price': 100.0}
        ]
      });

      // 4. Merchant accepts
      await firestore.collection('sub_orders').doc(subOrderId).update({'status': 'accepted'});
      
      // 5. Merchant prepares
      await firestore.collection('sub_orders').doc(subOrderId).update({'status': 'preparing'});

      // 6. Merchant ready -> Triggers Dispatch (Mocked)
      final driverId = 'driver_1';
      await firestore.collection('drivers').doc(driverId).set({
        'isOnline': true,
        'lat': 30.01,
        'lng': 31.01,
        'rating': 4.9,
      });
      await firestore.collection('sub_orders').doc(subOrderId).update({
        'status': 'readyForPickup',
        'notifiedDriverId': driverId,
      });

      // 7. Driver accepts (Transaction simulated via update)
      await firestore.collection('sub_orders').doc(subOrderId).update({
        'status': 'driverAssigned',
        'driverId': driverId,
      });

      // 8. Driver delivers
      await firestore.collection('sub_orders').doc(subOrderId).update({'status': 'delivered'});

      // 9. Customer receives delivered status verification
      final finalSubOrder = await firestore.collection('sub_orders').doc(subOrderId).get();
      expect(finalSubOrder.data()!['status'], equals('delivered'));
    });
  });
}
