import 'package:equatable/equatable.dart';
import 'cart_item_entity.dart';

/// Represents a group of items from a single merchant.
class MerchantCartGroup extends Equatable {
  const MerchantCartGroup({
    required this.merchantId,
    required this.merchantName,
    this.merchantImage,
    required this.items,
    this.deliveryFee = 0.0,
    this.taxes = 0.0,
  });

  final String merchantId;
  final String merchantName;
  final String? merchantImage;
  final List<CartItemEntity> items;
  final double deliveryFee;
  final double taxes;

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get total => subtotal + deliveryFee + taxes;

  MerchantCartGroup copyWith({
    String? merchantId,
    String? merchantName,
    String? merchantImage,
    List<CartItemEntity>? items,
    double? deliveryFee,
    double? taxes,
  }) {
    return MerchantCartGroup(
      merchantId: merchantId ?? this.merchantId,
      merchantName: merchantName ?? this.merchantName,
      merchantImage: merchantImage ?? this.merchantImage,
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      taxes: taxes ?? this.taxes,
    );
  }

  @override
  List<Object?> get props => [
        merchantId,
        merchantName,
        merchantImage,
        items,
        deliveryFee,
        taxes,
      ];
}

/// Represents the user's shopping cart containing multiple merchants.
class CartEntity extends Equatable {
  const CartEntity({
    required this.merchantGroups,
  });

  final List<MerchantCartGroup> merchantGroups;

  int get itemCount => merchantGroups.fold(
      0, (sum, group) => sum + group.items.fold(0, (s, item) => s + item.quantity));

  double get subtotal =>
      merchantGroups.fold(0.0, (sum, group) => sum + group.subtotal);

  double get deliveryFee =>
      merchantGroups.fold(0.0, (sum, group) => sum + group.deliveryFee);

  double get taxes => merchantGroups.fold(0.0, (sum, group) => sum + group.taxes);

  double get grandTotal =>
      merchantGroups.fold(0.0, (sum, group) => sum + group.total);

  bool get isEmpty => merchantGroups.isEmpty || itemCount == 0;

  CartEntity copyWith({
    List<MerchantCartGroup>? merchantGroups,
  }) {
    return CartEntity(
      merchantGroups: merchantGroups ?? this.merchantGroups,
    );
  }

  @override
  List<Object?> get props => [merchantGroups];
}
