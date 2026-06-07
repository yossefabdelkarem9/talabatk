import 'package:flutter_test/flutter_test.dart';
import 'package:talabatk/domain/entities/order_entity.dart';
import 'package:talabatk/domain/entities/cart_item_entity.dart';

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
      CartItemEntity(menuItemId: 'm1', restaurantId: 'r1', name: 'Pizza', unitPrice: 100, quantity: 1),
    ],
    subtotal: 100.0,
    deliveryFee: 15.0,
    taxes: 5.0,
    total: 120.0,
    status: OrderStatus.pending,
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
        CartItemEntity(menuItemId: 'm1', restaurantId: 'r1', name: 'Pizza', unitPrice: 100, quantity: 1),
      ],
      subtotal: 100.0,
      deliveryFee: 15.0,
      taxes: 5.0,
      total: 120.0,
      status: OrderStatus.pending,
      createdAt: date,
      updatedAt: date,
    );

    expect(tOrder, tOrder2);
  });

  test('OrderStatus extension returns correct arabic name', () {
    expect(OrderStatus.pending.nameAr, 'قيد المراجعة');
    expect(OrderStatus.accepted.nameAr, 'تم القبول');
    expect(OrderStatus.preparing.nameAr, 'قيد التحضير');
    expect(OrderStatus.onTheWay.nameAr, 'في الطريق');
    expect(OrderStatus.delivered.nameAr, 'تم التوصيل');
    expect(OrderStatus.cancelled.nameAr, 'ملغي');
  });
}
