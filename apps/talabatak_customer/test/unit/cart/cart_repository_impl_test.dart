import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/data/models/cart_item_model.dart';
import 'package:talabatak_customer/data/models/cart_model.dart';
import 'package:talabatak_customer/data/repositories/cart_repository_impl.dart';

import 'cart_repository_impl_test.mocks.dart';

@GenerateMocks([SharedPreferences])
void main() {
  late CartRepositoryImpl repository;
  late MockSharedPreferences mockPrefs;

  setUp(() {
    mockPrefs = MockSharedPreferences();
    repository = CartRepositoryImpl(prefs: mockPrefs);
  });

  const tCartModel = CartModel(
    merchantGroups: [
      MerchantCartGroupModel(
        merchantId: 'r1',
        merchantName: 'Test Res',
        items: [
          CartItemModel(
            menuItemId: 'm1',
            merchantId: 'r1',
            name: 'Pizza',
            unitPrice: 100.0,
            quantity: 1,
          ),
        ],
        deliveryFee: 15.0,
        taxes: 5.0,
      )
    ],
  );

  group('getCart', () {
    test('should return CartEntity when there is data in SharedPreferences', () async {
      final jsonStr = jsonEncode(tCartModel.toJson());
      when(mockPrefs.getString('talabatk_cart_v2')).thenReturn(jsonStr);

      final result = await repository.getCart();

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not be left'),
        (r) => expect(r, equals(tCartModel)),
      );
    });

    test('should return null when there is no data', () async {
      when(mockPrefs.getString(any)).thenReturn(null);

      final result = await repository.getCart();

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should not be left'),
        (r) => expect(r, isNull),
      );
    });

    test('should return CacheFailure when JSON decoding fails', () async {
      when(mockPrefs.getString(any)).thenReturn('invalid json');

      final result = await repository.getCart();

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<CacheFailure>()),
        (r) => fail('Should not be right'),
      );
    });
  });

  group('saveCart', () {
    test('should save string to SharedPreferences', () async {
      when(mockPrefs.setString(any, any)).thenAnswer((_) async => true);

      final result = await repository.saveCart(tCartModel);

      expect(result.isRight(), true);
      verify(mockPrefs.setString('talabatk_cart_v2', jsonEncode(tCartModel.toJson())));
    });

    test('should return CacheFailure when SharedPreferences throws', () async {
      when(mockPrefs.setString(any, any)).thenThrow(Exception());

      final result = await repository.saveCart(tCartModel);

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<CacheFailure>()),
        (r) => fail('Should not be right'),
      );
    });
  });

  group('clearCart', () {
    test('should remove key from SharedPreferences', () async {
      when(mockPrefs.remove(any)).thenAnswer((_) async => true);

      final result = await repository.clearCart();

      expect(result.isRight(), true);
      verify(mockPrefs.remove('talabatk_cart_v2'));
    });

    test('should return CacheFailure when SharedPreferences throws', () async {
      when(mockPrefs.remove(any)).thenThrow(Exception());

      final result = await repository.clearCart();

      expect(result.isLeft(), true);
    });
  });
}
