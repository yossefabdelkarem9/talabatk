import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';
import 'package:talabatak_customer/data/models/order_model.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/domain/repositories/order_repository.dart';
import 'package:talabatak_customer/data/models/cart_item_model.dart';

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository({required this.firestore});

  final FirebaseFirestore firestore;

  static const String _tag = 'FirestoreOrderRepository';
  static const String _ordersCollection = 'orders';

  @override
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order) async {
    try {
      final batch = firestore.batch();

      // 1. Group items by merchantId
      final Map<String, List<CartItemEntity>> merchantItems = {};
      for (var item in order.items) {
        if (!merchantItems.containsKey(item.merchantId)) {
          merchantItems[item.merchantId] = [];
        }
        merchantItems[item.merchantId]!.add(item);
      }

      // 2. Create Parent Order
      final orderRef = firestore.collection(_ordersCollection).doc();
      final updatedEntity = order.copyWith(
        id: orderRef.id,
        status: OrderStatus.orderReceived,
      );

      final orderWithId = OrderModel.fromEntity(updatedEntity);

      batch.set(orderRef, {
        ...orderWithId.toJson(),
        'merchantIds': merchantItems.keys.toList(),
        'driverIds': <String>[],
      });

      // 3. Enrich: customer profile, default address coords, merchant geo
      String customerPhone = '';
      String customerName = '';
      ({double lat, double lng})? customerCoords;
      try {
        final userDoc =
            await firestore.collection('users').doc(order.userId).get();
        final addressDoc = await firestore
            .collection('users')
            .doc(order.userId)
            .collection('addresses')
            .doc(order.addressId)
            .get();
        customerPhone = (userDoc.data()?['phone'] as String?) ?? '';
        customerName = (userDoc.data()?['name'] as String?) ?? '';
        final lat = (addressDoc.data()?['latitude'] as num?)?.toDouble() ?? 0.0;
        final lng = (addressDoc.data()?['longitude'] as num?)?.toDouble() ?? 0.0;
        customerCoords = (lat: lat, lng: lng);
      } catch (_) {
        // Enrichment is best-effort; order creation must not fail.
      }

      // 4. Create SubOrders
      for (var entry in merchantItems.entries) {
        final merchantId = entry.key;
        final items = entry.value;

        String merchantName = 'Unknown';
        ({double lat, double lng})? merchantCoords;
        try {
          final restaurantDoc =
              await firestore.collection('restaurants').doc(merchantId).get();
          merchantName = (restaurantDoc.data()?['name'] as String?) ?? merchantId;
          merchantCoords = (
            lat: (restaurantDoc.data()?['latitude'] as num?)?.toDouble() ?? 0.0,
            lng: (restaurantDoc.data()?['longitude'] as num?)?.toDouble() ?? 0.0,
          );
        } catch (_) {
          // Fallback below keeps order creation resilient.
        }

        final subtotal = items.fold(0.0, (acc, item) => acc + item.totalPrice);
        // We divide delivery fee evenly for now, or just assign 0 for tests

        final subOrderRef = firestore.collection('sub_orders').doc();
        batch.set(subOrderRef, {
          'id': subOrderRef.id,
          'parentOrderId': orderRef.id,
          'merchantId': merchantId,
          'merchantName': merchantName,
          'merchantLat': merchantCoords?.lat ?? 0.0,
          'merchantLng': merchantCoords?.lng ?? 0.0,
          'userId': order.userId,
          'customerPhone': customerPhone,
          'customerName': customerName,
          'customerLat': customerCoords?.lat ?? 0.0,
          'customerLng': customerCoords?.lng ?? 0.0,
          'addressId': order.addressId,
          'addressText': order.addressText,
          'items': items.map((i) => CartItemModel.fromEntity(i).toJson()).toList(),
          'subtotal': subtotal,
          'deliveryFee': 15.0, // Fixed for now
          'total': subtotal + 15.0,
          'status': OrderStatus.orderReceived.name,
          'paymentMethod': order.paymentMethod,
          'rejectedDrivers': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      return Right(orderWithId);
    } catch (e, stack) {
      AppLogger.error('Failed to create order and sub_orders',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> getOrder(String orderId) async {
    try {
      final doc = await firestore.collection(_ordersCollection).doc(orderId).get();
      if (!doc.exists) {
        return Left(FirestoreFailure.notFound());
      }
      return Right(OrderModel.fromJson(doc.data()!, doc.id));
    } catch (e, stack) {
      AppLogger.error('Failed to get order',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  @override
  Stream<Either<Failure, OrderEntity>> watchOrder(String orderId) {
    return firestore.collection(_ordersCollection).doc(orderId).snapshots().map<Either<Failure, OrderEntity>>((doc) {
      if (!doc.exists) {
        return Left(FirestoreFailure.notFound());
      }
      return Right(OrderModel.fromJson(doc.data()!, doc.id));
    }).handleError((error) {
      AppLogger.error('Stream error for order: $orderId', tag: _tag, error: error);
      return Left<Failure, OrderEntity>(FirestoreFailure.unknown());
    });
  }

  @override
  Stream<Either<Failure, List<OrderEntity>>> watchUserOrders(String userId, {int limit = 20}) {
    return firestore
          .collection(_ordersCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs.map((doc) => OrderModel.fromJson(doc.data(), doc.id)).toList();
      return Right<Failure, List<OrderEntity>>(orders);
    }).handleError((error) {
      AppLogger.error('Stream error for user orders', tag: _tag, error: error);
      return Left<Failure, List<OrderEntity>>(FirestoreFailure.unknown());
    });
  }

  @override
  Future<Either<Failure, void>> cancelOrder(String orderId) async {
    try {
      await firestore.collection(_ordersCollection).doc(orderId).update({
        'status': OrderStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return const Right(null);
    } catch (e, stack) {
      AppLogger.error('Failed to cancel order',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }
}
