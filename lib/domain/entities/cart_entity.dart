import 'package:equatable/equatable.dart';
import 'cart_item_entity.dart';

/// Represents the user's shopping cart.
class CartEntity extends Equatable {
  const CartEntity({
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantImage,
    required this.items,
    this.deliveryFee = 0.0,
    this.taxes = 0.0,
  });

  final String restaurantId;
  final String restaurantName;
  final String? restaurantImage;
  final List<CartItemEntity> items;
  final double deliveryFee;
  final double taxes;

  /// Computed total number of items in the cart.
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// Computed subtotal (sum of all item total prices).
  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Computed grand total (subtotal + deliveryFee + taxes).
  double get total => subtotal + deliveryFee + taxes;

  /// Returns whether the cart is empty.
  bool get isEmpty => items.isEmpty;

  CartEntity copyWith({
    String? restaurantId,
    String? restaurantName,
    String? restaurantImage,
    List<CartItemEntity>? items,
    double? deliveryFee,
    double? taxes,
  }) {
    return CartEntity(
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantImage: restaurantImage ?? this.restaurantImage,
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      taxes: taxes ?? this.taxes,
    );
  }

  @override
  List<Object?> get props => [
        restaurantId,
        restaurantName,
        restaurantImage,
        items,
        deliveryFee,
        taxes,
      ];
}
