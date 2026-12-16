import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';

void main() {
  final date = DateTime.now();
  final tOrder = OrderEntity(
    id: 'o1',
    userId: 'u1',
    restaurantId: 'r1',
    restaurantName: 'Test Res',
    addressId: 'a1',
    addressText: 'Street 1',
    items: const [
      CartItemEntity(menuItemId: 'm1', merchantId: 'r1', name: 'Pizza', unitPrice: 100, quantity: 1),
    ],
    subtotal: 100.0,
    deliveryFee: 15.0,
    taxes: 5.0,
    total: 120.0,
    status: OrderStatus.orderReceived,
    createdAt: date,
    updatedAt: date,
  );

  test('OrderEntity should be equal when fields are identical', () {
    final tOrder2 = OrderEntity(
      id: 'o1',
      userId: 'u1',
      restaurantId: 'r1',
      restaurantName: 'Test Res',
      addressId: 'a1',
      addressText: 'Street 1',
      items: const [
        CartItemEntity(menuItemId: 'm1', merchantId: 'r1', name: 'Pizza', unitPrice: 100, quantity: 1),
      ],
      subtotal: 100.0,
      deliveryFee: 15.0,
      taxes: 5.0,
      total: 120.0,
      status: OrderStatus.orderReceived,
      createdAt: date,
      updatedAt: date,
    );

    expect(tOrder, tOrder2);
  });

  test('OrderStatus extension returns correct arabic name', () {
    expect(OrderStatus.orderReceived.nameAr, 'تم استلام طلبك');
    expect(OrderStatus.accepted.nameAr, 'تم قبول الطلب');
    expect(OrderStatus.preparing.nameAr, 'جاري تجهيز الطلب');
    expect(OrderStatus.onTheWay.nameAr, 'السائق في الطريق إليك');
    expect(OrderStatus.arrived.nameAr, 'السائق وصل');
    expect(OrderStatus.delivered.nameAr, 'تم التسليم بنجاح');
    expect(OrderStatus.cancelled.nameAr, 'ملغي');
  });
}
