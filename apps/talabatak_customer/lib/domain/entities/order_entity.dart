import 'package:equatable/equatable.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';

enum OrderStatus {
  orderReceived,
  accepted,
  preparing,
  readyForPickup,
  driverAssigned,
  onTheWayToMerchant,
  atMerchant,
  pickedUp,
  onTheWay,
  arrived,
  delivered,
  cancelled,
  rejected,
  driverUnavailable,
}

extension OrderStatusExtension on OrderStatus {
  String get nameAr {
    switch (this) {
      case OrderStatus.orderReceived:
        return 'تم استلام طلبك';
      case OrderStatus.accepted:
        return 'تم قبول الطلب';
      case OrderStatus.preparing:
        return 'جاري تجهيز الطلب';
      case OrderStatus.readyForPickup:
        return 'الطلب جاهز للاستلام';
      case OrderStatus.driverAssigned:
        return 'تم تعيين سائق';
      case OrderStatus.onTheWayToMerchant:
        return 'السائق في طريقه للمتجر';
      case OrderStatus.atMerchant:
        return 'السائق وصل للمتجر';
      case OrderStatus.pickedUp:
        return 'تم استلام الطلب من المتجر';
      case OrderStatus.onTheWay:
        return 'السائق في الطريق إليك';
      case OrderStatus.arrived:
        return 'السائق وصل';
      case OrderStatus.delivered:
        return 'تم التسليم بنجاح';
      case OrderStatus.cancelled:
        return 'ملغي';
      case OrderStatus.rejected:
        return 'مرفوض';
      case OrderStatus.driverUnavailable:
        return 'لا يوجد سائقين متاحين';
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
    this.paymentMethod = 'cod',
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

  /// Payment method: 'cod' is the only active option for MVP.
  final String paymentMethod;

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
    String? paymentMethod,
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
      paymentMethod: paymentMethod ?? this.paymentMethod,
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
      paymentMethod,
    ];
}
