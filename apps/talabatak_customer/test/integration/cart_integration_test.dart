import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talabatak_customer/data/repositories/cart_repository_impl.dart';
import 'package:talabatak_customer/domain/entities/cart_item_entity.dart';
import 'package:talabatak_customer/domain/usecases/cart/cart_usecases.dart';
import 'package:talabatak_customer/presentation/providers/cart_provider.dart';
import 'package:talabatak_customer/presentation/providers/cart_state.dart';

void main() {
  late CartProvider provider;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    
    final repository = CartRepositoryImpl(prefs: prefs);
    provider = CartProvider(
      getCart: GetCartUseCase(repository),
      saveCart: SaveCartUseCase(repository),
      clearCart: ClearCartUseCase(repository),
    );
  });

  const item1 = CartItemEntity(
    menuItemId: 'm1',
    merchantId: 'r1',
    name: 'Burger',
    unitPrice: 50.0,
    quantity: 1,
  );

  test('Integration Scenarios', () async {
    // Scenario 8: Empty cart state
    await provider.loadCart();
    expect(provider.state, isA<CartEmpty>());
    expect(provider.isEmpty, true);

    // Scenario 1: Add item
    await provider.addItem(item: item1, merchantName: 'Res A');
    expect(provider.state, isA<CartLoaded>());
    expect(provider.cart!.itemCount, 1);
    expect(provider.cart!.subtotal, 50.0);

    // Scenario 2: Increase quantity
    await provider.increaseQuantity('m1');
    expect(provider.cart!.itemCount, 2);
    expect(provider.cart!.subtotal, 100.0);

    // Scenario 3: Decrease quantity
    await provider.decreaseQuantity('m1');
    expect(provider.cart!.itemCount, 1);
    expect(provider.cart!.subtotal, 50.0);

    // Scenario 7: Multi-merchant support
    final canAddDifferent = provider.canAddItem('r2');
    expect(canAddDifferent, true); // It is now allowed to add from different merchants

    // Scenario 4: Remove item
    await provider.removeItem('m1');
    expect(provider.state, isA<CartEmpty>());

    // Scenario 6: Persistence restore
    await provider.addItem(item: item1, merchantName: 'Res A');
    expect(provider.cart!.itemCount, 1);
    
    // Simulate restart
    final newProvider = CartProvider(
      getCart: GetCartUseCase(CartRepositoryImpl(prefs: prefs)),
      saveCart: SaveCartUseCase(CartRepositoryImpl(prefs: prefs)),
      clearCart: ClearCartUseCase(CartRepositoryImpl(prefs: prefs)),
    );
    await newProvider.loadCart();
    expect(newProvider.state, isA<CartLoaded>());
    expect(newProvider.cart!.itemCount, 1);

    // Scenario 5: Clear cart
    await newProvider.clearCart();
    expect(newProvider.state, isA<CartEmpty>());
    expect(prefs.containsKey('talabatk_cart_v2'), false);
  });
}
