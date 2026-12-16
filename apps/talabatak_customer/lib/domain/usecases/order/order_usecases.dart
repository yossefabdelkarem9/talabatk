import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/core/usecases/use_case.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/domain/repositories/order_repository.dart';

class CreateOrderUseCase implements UseCase<OrderEntity, CreateOrderParams> {
  CreateOrderUseCase(this.repository);

  final OrderRepository repository;

  @override
  Future<Either<Failure, OrderEntity>> call(CreateOrderParams params) {
    return repository.createOrder(params.order);
  }
}

class CreateOrderParams extends Equatable {
  const CreateOrderParams({required this.order});
  final OrderEntity order;

  @override
  List<Object?> get props => [order];
}

class GetOrderUseCase implements UseCase<OrderEntity, String> {
  GetOrderUseCase(this.repository);

  final OrderRepository repository;

  @override
  Future<Either<Failure, OrderEntity>> call(String params) {
    return repository.getOrder(params);
  }
}

class WatchOrderUseCase {
  WatchOrderUseCase(this.repository);

  final OrderRepository repository;

  Stream<Either<Failure, OrderEntity>> call(String orderId) {
    return repository.watchOrder(orderId);
  }
}

class WatchUserOrdersUseCase {
  WatchUserOrdersUseCase(this.repository);

  final OrderRepository repository;

  Stream<Either<Failure, List<OrderEntity>>> call(String userId, {int limit = 20}) {
    return repository.watchUserOrders(userId, limit: limit);
  }
}

class CancelOrderUseCase implements UseCase<void, String> {
  CancelOrderUseCase(this.repository);

  final OrderRepository repository;

  @override
  Future<Either<Failure, void>> call(String params) {
    return repository.cancelOrder(params);
  }
}
