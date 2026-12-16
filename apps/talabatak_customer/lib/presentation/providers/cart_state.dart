import 'package:equatable/equatable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/cart_entity.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  const CartLoaded(this.cart);

  final CartEntity cart;

  @override
  List<Object?> get props => [cart];
}

class CartEmpty extends CartState {
  const CartEmpty();
}

class CartError extends CartState {
  const CartError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
