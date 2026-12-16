import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/domain/entities/restaurant_entity.dart';

void main() {
  group('RestaurantEntity', () {
    const restaurant = RestaurantEntity(
      id: 'r1',
      name: 'مطعم التيست',
      logoUrl: 'https://example.com/logo.png',
      rating: 4.6,
      reviewsCount: 120,
      deliveryFee: 15.0,
      minimumOrder: 50.0,
      estimatedDeliveryMinutes: 30,
      categoryIds: ['cat1', 'cat2'],
      isOpen: true,
      latitude: 30.0626,
      longitude: 31.2497,
      address: 'شارع التحرير، القاهرة',
    );

    const closedRestaurant = RestaurantEntity(
      id: 'r2',
      name: 'مطعم مغلق',
      logoUrl: '',
      rating: 3.2,
      reviewsCount: 10,
      deliveryFee: 0.0,
      minimumOrder: 30.0,
      estimatedDeliveryMinutes: 45,
      categoryIds: ['cat1'],
      isOpen: false,
      latitude: 0,
      longitude: 0,
      address: 'شارع النيل',
    );

    // ─── isTopRated ─────────────────────────────────────────────────

    test('isTopRated returns true when rating >= 4.5', () {
      expect(restaurant.isTopRated, isTrue);
    });

    test('isTopRated returns false when rating < 4.5', () {
      expect(closedRestaurant.isTopRated, isFalse);
    });

    test('isTopRated returns true exactly at 4.5 boundary', () {
      const boundary = RestaurantEntity(
        id: 'r3',
        name: 'Test',
        logoUrl: '',
        rating: 4.5,
        reviewsCount: 1,
        deliveryFee: 0,
        minimumOrder: 0,
        estimatedDeliveryMinutes: 20,
        categoryIds: [],
        isOpen: true,
        latitude: 0,
        longitude: 0,
        address: '',
      );
      expect(boundary.isTopRated, isTrue);
    });

    // ─── deliveryFeeDisplay ──────────────────────────────────────────

    test('deliveryFeeDisplay returns "مجاني" when fee is zero', () {
      expect(closedRestaurant.deliveryFeeDisplay, equals('مجاني'));
    });

    test('deliveryFeeDisplay formats non-zero fee correctly', () {
      expect(restaurant.deliveryFeeDisplay, equals('15 ج.م'));
    });

    // ─── estimatedTimeDisplay ────────────────────────────────────────

    test('estimatedTimeDisplay appends دقيقة', () {
      expect(restaurant.estimatedTimeDisplay, equals('30 دقيقة'));
    });

    // ─── openStatusLabel ─────────────────────────────────────────────

    test('openStatusLabel is مفتوح when isOpen is true', () {
      expect(restaurant.openStatusLabel, equals('مفتوح'));
    });

    test('openStatusLabel is مغلق when isOpen is false', () {
      expect(closedRestaurant.openStatusLabel, equals('مغلق'));
    });

    // ─── copyWith ────────────────────────────────────────────────────

    test('copyWith preserves unchanged fields', () {
      final copy = restaurant.copyWith(name: 'مطعم محدّث');
      expect(copy.id, equals(restaurant.id));
      expect(copy.name, equals('مطعم محدّث'));
      expect(copy.rating, equals(restaurant.rating));
      expect(copy.isOpen, equals(restaurant.isOpen));
    });

    test('copyWith with isOpen=false changes open status', () {
      final copy = restaurant.copyWith(isOpen: false);
      expect(copy.isOpen, isFalse);
      expect(copy.openStatusLabel, equals('مغلق'));
    });

    // ─── Equatable ───────────────────────────────────────────────────

    test('two instances with same fields are equal', () {
      const a = RestaurantEntity(
        id: 'r1',
        name: 'مطعم',
        logoUrl: '',
        rating: 4.0,
        reviewsCount: 10,
        deliveryFee: 5,
        minimumOrder: 20,
        estimatedDeliveryMinutes: 25,
        categoryIds: ['c1'],
        isOpen: true,
        latitude: 0,
        longitude: 0,
        address: 'شارع',
      );
      const b = RestaurantEntity(
        id: 'r1',
        name: 'مطعم',
        logoUrl: '',
        rating: 4.0,
        reviewsCount: 10,
        deliveryFee: 5,
        minimumOrder: 20,
        estimatedDeliveryMinutes: 25,
        categoryIds: ['c1'],
        isOpen: true,
        latitude: 0,
        longitude: 0,
        address: 'شارع',
      );
      expect(a, equals(b));
    });

    test('two instances with different IDs are not equal', () {
      final diff = restaurant.copyWith(id: 'r99');
      expect(restaurant, isNot(equals(diff)));
    });
  });
}
