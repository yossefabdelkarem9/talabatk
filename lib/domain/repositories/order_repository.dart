import 'package:dartz/dartz.dart';
import 'package:talabatk/core/errors/failures.dart';
import 'package:talabatk/domain/entities/order_entity.dart';

abstract class OrderRepository {
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order);
  Future<Either<Failure, OrderEntity>> getOrder(String orderId);
  Stream<Either<Failure, OrderEntity>> watchOrder(String orderId);
  Stream<Either<Failure, List<OrderEntity>>> watchUserOrders(String userId);
  Future<Either<Failure, void>> cancelOrder(String orderId);
}
