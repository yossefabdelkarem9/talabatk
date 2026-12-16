import '../../domain/entities/cart_entity.dart';
import 'cart_item_model.dart';

/// Data model for [MerchantCartGroup]
class MerchantCartGroupModel extends MerchantCartGroup {
  const MerchantCartGroupModel({
    required super.merchantId,
    required super.merchantName,
    super.merchantImage,
    required super.items,
    super.deliveryFee = 0.0,
    super.taxes = 0.0,
  });

  factory MerchantCartGroupModel.fromEntity(MerchantCartGroup entity) {
    return MerchantCartGroupModel(
      merchantId: entity.merchantId,
      merchantName: entity.merchantName,
      merchantImage: entity.merchantImage,
      items: entity.items.map((i) => CartItemModel.fromEntity(i)).toList(),
      deliveryFee: entity.deliveryFee,
      taxes: entity.taxes,
    );
  }

  factory MerchantCartGroupModel.fromJson(Map<String, dynamic> json) {
    return MerchantCartGroupModel(
      merchantId: json['merchantId'] as String,
      merchantName: json['merchantName'] as String,
      merchantImage: json['merchantImage'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((i) => CartItemModel.fromJson(i as Map<String, dynamic>))
          .toList(),
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      taxes: (json['taxes'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'merchantId': merchantId,
      'merchantName': merchantName,
      if (merchantImage != null) 'merchantImage': merchantImage,
      'items': items.map((i) => CartItemModel.fromEntity(i).toJson()).toList(),
      'deliveryFee': deliveryFee,
      'taxes': taxes,
    };
  }
}

/// Data model for [CartEntity]
class CartModel extends CartEntity {
  const CartModel({
    required super.merchantGroups,
  });

  factory CartModel.fromEntity(CartEntity entity) {
    return CartModel(
      merchantGroups: entity.merchantGroups
          .map((g) => MerchantCartGroupModel.fromEntity(g))
          .toList(),
    );
  }

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      merchantGroups: (json['merchantGroups'] as List<dynamic>?)
              ?.map((g) =>
                  MerchantCartGroupModel.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'merchantGroups': merchantGroups
          .map((g) => MerchantCartGroupModel.fromEntity(g).toJson())
          .toList(),
    };
  }
}
