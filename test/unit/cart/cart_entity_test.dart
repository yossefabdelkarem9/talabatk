import 'package:flutter_test/flutter_test.dart';
import 'package:talabatk/domain/entities/cart_entity.dart';
import 'package:talabatk/domain/entities/cart_item_entity.dart';

void main() {
  group('CartEntity', () {
    const item1 = CartItemEntity(
      menuItemId: 'm1',
      restaurantId: 'r1',
      name: 'Burger',
      unitPrice: 50.0,
      quantity: 2,
    );
    const item2 = CartItemEntity(
      menuItemId: 'm2',
      restaurantId: 'r1',
      name: 'Fries',
      unitPrice: 20.0,
      quantity: 1,
    );

    test('should calculate totals and counts correctly', () {
      const cart = CartEntity(
        restaurantId: 'r1',
        restaurantName: 'Test Restaurant',
        items: [item1, item2],
        deliveryFee: 15.0,
        taxes: 5.0,
      );

      expect(cart.itemCount, 3); // 2 + 1
      expect(cart.subtotal, 120.0); // (50*2) + (20*1)
      expect(cart.total, 140.0); // 120 + 15 + 5
      expect(cart.isEmpty, false);
    });

    test('should report empty when no items exist', () {
      const cart = CartEntity(
        restaurantId: 'r1',
        restaurantName: 'Test Restaurant',
        items: [],
      );

      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0.0);
      expect(cart.total, 0.0);
      expect(cart.isEmpty, true);
    });

    test('copyWith should replace properties', () {
      const cart = CartEntity(
        restaurantId: 'r1',
        restaurantName: 'Res A',
        items: [item1],
      );

      final updated = cart.copyWith(restaurantName: 'Res B', deliveryFee: 10.0);

      expect(updated.restaurantName, 'Res B');
      expect(updated.deliveryFee, 10.0);
      expect(updated.items.length, 1);
    });
  });

  group('CartItemEntity', () {
    test('should calculate total price correctly', () {
      const item = CartItemEntity(
        menuItemId: 'm1',
        restaurantId: 'r1',
        name: 'Burger',
        unitPrice: 55.5,
        quantity: 3,
      );

      expect(item.totalPrice, 166.5);
    });

    test('copyWith should update quantity', () {
      const item = CartItemEntity(
        menuItemId: 'm1',
        restaurantId: 'r1',
        name: 'Burger',
        unitPrice: 50.0,
        quantity: 1,
      );

      final updated = item.copyWith(quantity: 2);
      expect(updated.quantity, 2);
      expect(updated.totalPrice, 100.0);
    });
  });
}
