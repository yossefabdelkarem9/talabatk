import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/domain/entities/menu_item_entity.dart';

void main() {
  group('MenuItemEntity', () {
    const item = MenuItemEntity(
      id: 'm1',
      restaurantId: 'r1',
      categoryId: 'cat1',
      name: 'بيتزا مرغريتا',
      price: 120.0,
      isAvailable: true,
      sortOrder: 1,
    );

    const discountedItem = MenuItemEntity(
      id: 'm2',
      restaurantId: 'r1',
      categoryId: 'cat1',
      name: 'برغر خاص',
      price: 80.0,
      discountPrice: 60.0,
      isAvailable: true,
      sortOrder: 2,
    );

    const unavailableItem = MenuItemEntity(
      id: 'm3',
      restaurantId: 'r1',
      categoryId: 'cat2',
      name: 'كشري',
      price: 40.0,
      isAvailable: false,
      sortOrder: 3,
    );

    // ─── effectivePrice ──────────────────────────────────────────────

    test('effectivePrice is price when no discount', () {
      expect(item.effectivePrice, equals(120.0));
    });

    test('effectivePrice is discountPrice when discount set', () {
      expect(discountedItem.effectivePrice, equals(60.0));
    });

    // ─── hasDiscount ─────────────────────────────────────────────────

    test('hasDiscount is false when no discountPrice', () {
      expect(item.hasDiscount, isFalse);
    });

    test('hasDiscount is true when discountPrice < price', () {
      expect(discountedItem.hasDiscount, isTrue);
    });

    test('hasDiscount is false when discountPrice equals price', () {
      const same = MenuItemEntity(
        id: 'mx',
        restaurantId: 'r1',
        categoryId: 'cat1',
        name: 'Test',
        price: 50.0,
        discountPrice: 50.0,
        isAvailable: true,
        sortOrder: 0,
      );
      expect(same.hasDiscount, isFalse);
    });

    // ─── discountPercentage ──────────────────────────────────────────

    test('discountPercentage is 0 when no discount', () {
      expect(item.discountPercentage, equals(0));
    });

    test('discountPercentage calculates correctly: 80→60 = 25%', () {
      expect(discountedItem.discountPercentage, equals(25));
    });

    // ─── priceDisplay ────────────────────────────────────────────────

    test('priceDisplay shows effectivePrice with currency', () {
      expect(discountedItem.priceDisplay, equals('60.00 ج.م'));
    });

    test('priceDisplay for non-discounted item', () {
      expect(item.priceDisplay, equals('120.00 ج.م'));
    });

    // ─── originalPriceDisplay ────────────────────────────────────────

    test('originalPriceDisplay shows original price', () {
      expect(discountedItem.originalPriceDisplay, equals('80.00 ج.م'));
    });

    // ─── isAvailable ─────────────────────────────────────────────────

    test('isAvailable true for available item', () {
      expect(item.isAvailable, isTrue);
    });

    test('isAvailable false for unavailable item', () {
      expect(unavailableItem.isAvailable, isFalse);
    });

    // ─── copyWith ────────────────────────────────────────────────────

    test('copyWith changes only specified field', () {
      final copy = item.copyWith(isAvailable: false);
      expect(copy.id, equals(item.id));
      expect(copy.isAvailable, isFalse);
      expect(copy.price, equals(item.price));
    });

    test('copyWith adds discountPrice', () {
      final copy = item.copyWith(discountPrice: 90.0);
      expect(copy.hasDiscount, isTrue);
      expect(copy.effectivePrice, equals(90.0));
    });

    // ─── Equatable ───────────────────────────────────────────────────

    test('identical items are equal', () {
      const a = MenuItemEntity(
        id: 'm1',
        restaurantId: 'r1',
        categoryId: 'cat1',
        name: 'بيتزا مرغريتا',
        price: 120.0,
        isAvailable: true,
        sortOrder: 1,
      );
      const b = MenuItemEntity(
        id: 'm1',
        restaurantId: 'r1',
        categoryId: 'cat1',
        name: 'بيتزا مرغريتا',
        price: 120.0,
        isAvailable: true,
        sortOrder: 1,
      );
      expect(a, equals(b));
    });

    test('items with different ids are not equal', () {
      const diff = MenuItemEntity(
        id: 'm99',
        restaurantId: 'r1',
        categoryId: 'cat1',
        name: 'بيتزا مرغريتا',
        price: 120.0,
        isAvailable: true,
        sortOrder: 1,
      );
      expect(item, isNot(equals(diff)));
    });
  });
}
