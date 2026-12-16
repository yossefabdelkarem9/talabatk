import 'package:flutter_test/flutter_test.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:talabatak_customer/core/usecases/use_case.dart';
import 'package:talabatak_customer/domain/entities/cart_entity.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';
import 'package:talabatak_customer/domain/usecases/cart/cart_usecases.dart';
import 'package:talabatak_customer/presentation/providers/cart_provider.dart';
import 'package:talabatak_customer/presentation/providers/cart_state.dart';

import 'cart_provider_test.mocks.dart';

@GenerateMocks([GetCartUseCase, SaveCartUseCase, ClearCartUseCase])
void main() {
  late CartProvider provider;
  late MockGetCartUseCase mockGetCart;
  late MockSaveCartUseCase mockSaveCart;
  late MockClearCartUseCase mockClearCart;

  setUp(() {
    mockGetCart = MockGetCartUseCase();
    mockSaveCart = MockSaveCartUseCase();
    mockClearCart = MockClearCartUseCase();

    provider = CartProvider(
      getCart: mockGetCart,
      saveCart: mockSaveCart,
      clearCart: mockClearCart,
    );
  });

  const tItem = CartItemEntity(
    menuItemId: 'm1',
    merchantId: 'r1',
    name: 'Burger',
    unitPrice: 50.0,
    quantity: 1,
  );

  const tGroup = MerchantCartGroup(
    merchantId: 'r1',
    merchantName: 'Test Res',
    items: [tItem],
    deliveryFee: 15.0,
    taxes: 0.0,
  );

  const tCart = CartEntity(
    merchantGroups: [tGroup],
  );

  group('loadCart', () {
    test('should set CartEmpty when cart is null', () async {
      when(mockGetCart(const NoParams())).thenAnswer((_) async => const Right(null));

      await provider.loadCart();

      expect(provider.state, isA<CartEmpty>());
    });

    test('should set CartLoaded when cart is present', () async {
      when(mockGetCart(const NoParams())).thenAnswer((_) async => const Right(tCart));

      await provider.loadCart();

      expect(provider.state, isA<CartLoaded>());
      expect(provider.cart, equals(tCart));
    });
  });

  group('addItem', () {
    test('should add item when cart is empty', () async {
      when(mockSaveCart(any)).thenAnswer((_) async => const Right(null));

      await provider.addItem(
        item: tItem,
        merchantName: 'Test Res',
      );

      expect(provider.state, isA<CartLoaded>());
      expect(provider.cart!.merchantGroups.length, 1);
      expect(provider.cart!.merchantGroups.first.items.length, 1);
      verify(mockSaveCart(any)).called(1);
    });

    test('should increase quantity if item already exists', () async {
      when(mockGetCart(const NoParams())).thenAnswer((_) async => const Right(tCart));
      when(mockSaveCart(any)).thenAnswer((_) async => const Right(null));

      await provider.loadCart();
      await provider.addItem(item: tItem, merchantName: 'Test Res');

      expect(provider.cart!.merchantGroups.first.items.first.quantity, 2);
    });

    test('should allow adding item from different merchant (Multi-Merchant supported)', () async {
      when(mockGetCart(const NoParams())).thenAnswer((_) async => const Right(tCart));
      when(mockSaveCart(any)).thenAnswer((_) async => const Right(null));

      await provider.loadCart();
      
      const otherItem = CartItemEntity(
        menuItemId: 'm2',
        merchantId: 'r2',
        name: 'Pizza',
        unitPrice: 100.0,
        quantity: 1,
      );

      await provider.addItem(item: otherItem, merchantName: 'Other Res');

      // Cart should now have 2 groups
      expect(provider.cart!.merchantGroups.length, 2);
      expect(provider.cart!.merchantGroups[1].items.first.menuItemId, 'm2');
    });
  });

  group('increase/decrease quantity', () {
    test('decrease quantity should reduce count or remove item', () async {
      final cartWith2 = CartEntity(merchantGroups: [
        tGroup.copyWith(items: [tItem.copyWith(quantity: 2)])
      ]);
      when(mockGetCart(const NoParams())).thenAnswer((_) async => Right(cartWith2));
      when(mockSaveCart(any)).thenAnswer((_) async => const Right(null));
      when(mockClearCart(const NoParams())).thenAnswer((_) async => const Right(null));

      await provider.loadCart();
      
      await provider.decreaseQuantity('m1');
      expect(provider.cart!.merchantGroups.first.items.first.quantity, 1);

      await provider.decreaseQuantity('m1'); // Should remove and clear cart since it is empty
      expect(provider.state, isA<CartEmpty>());
    });
  });

  group('clearCart', () {
    test('should set state to empty', () async {
      when(mockClearCart(const NoParams())).thenAnswer((_) async => const Right(null));

      await provider.clearCart();

      expect(provider.state, isA<CartEmpty>());
    });
  });
}
