import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:talabatk/core/errors/failures.dart';
import 'package:talabatk/core/logger/app_logger.dart';
import 'package:talabatk/data/models/order_model.dart';
import 'package:talabatk/domain/entities/order_entity.dart';
import 'package:talabatk/domain/repositories/order_repository.dart';

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository({required this.firestore});

  final FirebaseFirestore firestore;

  static const String _tag = 'FirestoreOrderRepository';
  static const String _ordersCollection = 'orders';

  @override
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order) async {
    try {
      final docRef = firestore.collection(_ordersCollection).doc();
      final orderWithId = OrderModel.fromEntity(order).copyWith(id: docRef.id) as OrderModel;
      
      await docRef.set(orderWithId.toJson());
      return Right(orderWithId);
    } catch (e, stack) {
      AppLogger.error('Failed to create order',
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
  Stream<Either<Failure, List<OrderEntity>>> watchUserOrders(String userId) {
    return firestore
        .collection(_ordersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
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
