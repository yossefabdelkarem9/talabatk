import 'package:equatable/equatable.dart';

/// Represents a single line item inside the shopping cart.
class CartItemEntity extends Equatable {
  const CartItemEntity({
    required this.menuItemId,
    required this.merchantId,
    required this.name,
    this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.notes,
  });

  final String menuItemId;
  final String merchantId;
  final String name;
  final String? imageUrl;
  final double unitPrice;
  final int quantity;
  final String? notes;

  /// Computed total price for this cart item (unitPrice * quantity).
  double get totalPrice => unitPrice * quantity;

  CartItemEntity copyWith({
    String? menuItemId,
    String? merchantId,
    String? name,
    String? imageUrl,
    double? unitPrice,
    int? quantity,
    String? notes,
  }) {
    return CartItemEntity(
      menuItemId: menuItemId ?? this.menuItemId,
      merchantId: merchantId ?? this.merchantId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        menuItemId,
        merchantId,
        name,
        imageUrl,
        unitPrice,
        quantity,
        notes,
      ];
}
