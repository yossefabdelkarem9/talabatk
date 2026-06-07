import '../../domain/entities/cart_entity.dart';
import 'cart_item_model.dart';

/// Data model for [CartEntity]
class CartModel extends CartEntity {
  const CartModel({
    required super.restaurantId,
    required super.restaurantName,
    super.restaurantImage,
    required super.items,
    super.deliveryFee = 0.0,
    super.taxes = 0.0,
  });

  factory CartModel.fromEntity(CartEntity entity) {
    return CartModel(
      restaurantId: entity.restaurantId,
      restaurantName: entity.restaurantName,
      restaurantImage: entity.restaurantImage,
      items: entity.items.map((i) => CartItemModel.fromEntity(i)).toList(),
      deliveryFee: entity.deliveryFee,
      taxes: entity.taxes,
    );
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantImage: json['restaurantImage'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((i) => CartItemModel.fromJson(i as Map<String, dynamic>))
          .toList(),
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      taxes: (json['taxes'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      if (restaurantImage != null) 'restaurantImage': restaurantImage,
      'items': items.map((i) => CartItemModel.fromEntity(i).toJson()).toList(),
      'deliveryFee': deliveryFee,
      'taxes': taxes,
    };
  }
}
