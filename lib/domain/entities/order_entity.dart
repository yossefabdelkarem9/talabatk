import 'package:equatable/equatable.dart';
import 'package:talabatk/domain/entities/cart_item_entity.dart';

enum OrderStatus {
  pending,
  accepted,
  preparing,
  onTheWay,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get nameAr {
    switch (this) {
      case OrderStatus.pending:
        return 'قيد المراجعة';
      case OrderStatus.accepted:
        return 'تم القبول';
      case OrderStatus.preparing:
        return 'قيد التحضير';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التوصيل';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }
}

class OrderEntity extends Equatable {
  const OrderEntity({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.restaurantName,
    required this.addressId,
    required this.addressText,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxes,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String restaurantId;
  final String restaurantName;
  final String addressId;
  final String addressText;
  final List<CartItemEntity> items;
  final double subtotal;
  final double deliveryFee;
  final double taxes;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderEntity copyWith({
    String? id,
    String? userId,
    String? restaurantId,
    String? restaurantName,
    String? addressId,
    String? addressText,
    List<CartItemEntity>? items,
    double? subtotal,
    double? deliveryFee,
    double? taxes,
    double? total,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      addressId: addressId ?? this.addressId,
      addressText: addressText ?? this.addressText,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      taxes: taxes ?? this.taxes,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        restaurantId,
        restaurantName,
        addressId,
        addressText,
        items,
        subtotal,
        deliveryFee,
        taxes,
        total,
        status,
        createdAt,
        updatedAt,
      ];
}
