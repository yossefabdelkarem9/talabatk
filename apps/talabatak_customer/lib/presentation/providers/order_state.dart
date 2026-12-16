import 'package:equatable/equatable.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';

sealed class OrderState extends Equatable {
  const OrderState();

  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {
  const OrderInitial();
}

class OrderLoading extends OrderState {
  const OrderLoading();
}

class OrderCreated extends OrderState {
  const OrderCreated(this.orderId);
  final String orderId;

  @override
  List<Object?> get props => [orderId];
}

class OrderLoaded extends OrderState {
  const OrderLoaded(this.orders);
  final List<OrderEntity> orders;

  @override
  List<Object?> get props => [orders];
}

class OrderError extends OrderState {
  const OrderError(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
