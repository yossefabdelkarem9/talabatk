import '../../domain/entities/cart_item_entity.dart';

/// Data model for [CartItemEntity]
class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.menuItemId,
    required super.restaurantId,
    required super.name,
    super.imageUrl,
    required super.unitPrice,
    required super.quantity,
    super.notes,
  });

  factory CartItemModel.fromEntity(CartItemEntity entity) {
    return CartItemModel(
      menuItemId: entity.menuItemId,
      restaurantId: entity.restaurantId,
      name: entity.name,
      imageUrl: entity.imageUrl,
      unitPrice: entity.unitPrice,
      quantity: entity.quantity,
      notes: entity.notes,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      menuItemId: json['menuItemId'] as String,
      restaurantId: json['restaurantId'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'restaurantId': restaurantId,
      'name': name,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'unitPrice': unitPrice,
      'quantity': quantity,
      if (notes != null) 'notes': notes,
    };
  }
}
