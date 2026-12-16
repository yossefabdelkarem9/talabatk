import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/domain/entities/cart_entity.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';

void main() {
  group('CartEntity & MerchantCartGroup', () {
    const item1 = CartItemEntity(
      menuItemId: 'm1',
      merchantId: 'r1',
      name: 'Burger',
      unitPrice: 50.0,
      quantity: 2,
    );
    const item2 = CartItemEntity(
      menuItemId: 'm2',
      merchantId: 'r1',
      name: 'Fries',
      unitPrice: 20.0,
      quantity: 1,
    );
    const item3 = CartItemEntity(
      menuItemId: 'p1',
      merchantId: 'p2',
      name: 'Panadol',
      unitPrice: 40.0,
      quantity: 1,
    );

    test('should calculate totals and counts correctly across groups', () {
      const group1 = MerchantCartGroup(
        merchantId: 'r1',
        merchantName: 'Test Restaurant',
        items: [item1, item2],
        deliveryFee: 15.0,
        taxes: 5.0,
      );

      const group2 = MerchantCartGroup(
        merchantId: 'p2',
        merchantName: 'Pharmacy',
        items: [item3],
        deliveryFee: 10.0,
        taxes: 0.0,
      );

      const cart = CartEntity(merchantGroups: [group1, group2]);

      expect(cart.itemCount, 4); // 2 + 1 + 1
      expect(cart.subtotal, 160.0); // (120) + (40)
      expect(cart.grandTotal, 190.0); // 160 + (15+10) + 5
      expect(cart.isEmpty, false);
    });

    test('should report empty when no items exist', () {
      const cart = CartEntity(merchantGroups: []);

      expect(cart.itemCount, 0);
      expect(cart.subtotal, 0.0);
      expect(cart.grandTotal, 0.0);
      expect(cart.isEmpty, true);
    });
  });

  group('CartItemEntity', () {
    test('should calculate total price correctly', () {
      const item = CartItemEntity(
        menuItemId: 'm1',
        merchantId: 'r1',
        name: 'Burger',
        unitPrice: 55.5,
        quantity: 3,
      );

      expect(item.totalPrice, 166.5);
    });

    test('copyWith should update quantity', () {
      const item = CartItemEntity(
        menuItemId: 'm1',
        merchantId: 'r1',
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
