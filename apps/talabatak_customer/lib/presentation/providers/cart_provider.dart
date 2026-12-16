import 'package:flutter/foundation.dart';
import '../../core/logger/app_logger.dart';
import '../../core/usecases/use_case.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/usecases/cart/cart_usecases.dart';
import 'cart_state.dart';

class CartProvider extends ChangeNotifier {
  CartProvider({
    required GetCartUseCase getCart,
    required SaveCartUseCase saveCart,
    required ClearCartUseCase clearCart,
  })  : _getCart = getCart,
        _saveCart = saveCart,
        _clearCart = clearCart;

  final GetCartUseCase _getCart;
  final SaveCartUseCase _saveCart;
  final ClearCartUseCase _clearCart;

  static const String _tag = 'CartProvider';

  CartState _state = const CartInitial();
  CartState get state => _state;

  CartEntity? get cart => switch (_state) {
        CartLoaded s => s.cart,
        _ => null,
      };

  bool get isLoading => _state is CartLoading;
  bool get isEmpty => _state is CartEmpty;

  Future<void> loadCart() async {
    _setState(const CartLoading());
    final result = await _getCart(const NoParams());
    result.fold(
      (failure) {
        AppLogger.error('Failed to load cart', tag: _tag);
        _setState(CartError(failure));
      },
      (cart) {
        if (cart == null || cart.isEmpty) {
          _setState(const CartEmpty());
        } else {
          _setState(CartLoaded(cart));
        }
      },
    );
  }

  /// Checks if adding a new item from [merchantId] is allowed.
  /// For multi-merchant carts, this always returns true.
  bool canAddItem(String merchantId) {
    return true;
  }

  Future<void> addItem({
    required CartItemEntity item,
    required String merchantName,
    String? merchantImage,
  }) async {
    List<MerchantCartGroup> currentGroups = cart?.merchantGroups != null
        ? List.from(cart!.merchantGroups)
        : [];

    final groupIndex = currentGroups.indexWhere((g) => g.merchantId == item.merchantId);

    if (groupIndex >= 0) {
      // Merchant group exists
      final group = currentGroups[groupIndex];
      final currentItems = List<CartItemEntity>.from(group.items);
      final itemIndex = currentItems.indexWhere((i) => i.menuItemId == item.menuItemId);

      if (itemIndex >= 0) {
        final existing = currentItems[itemIndex];
        currentItems[itemIndex] = existing.copyWith(quantity: existing.quantity + item.quantity);
      } else {
        currentItems.add(item);
      }

      currentGroups[groupIndex] = group.copyWith(items: currentItems);
    } else {
      // New merchant group
      currentGroups.add(MerchantCartGroup(
        merchantId: item.merchantId,
        merchantName: merchantName,
        merchantImage: merchantImage,
        items: [item],
        deliveryFee: 15.0, // Should be fetched from merchant data
        taxes: 0.0,
      ));
    }

    final newCart = CartEntity(merchantGroups: currentGroups);
    _setState(CartLoaded(newCart));
    await _saveCart(SaveCartParams(cart: newCart));
  }

  Future<void> removeItem(String menuItemId) async {
    if (cart == null) return;

    List<MerchantCartGroup> currentGroups = List.from(cart!.merchantGroups);
    
    for (int i = 0; i < currentGroups.length; i++) {
      final group = currentGroups[i];
      final currentItems = List<CartItemEntity>.from(group.items);
      final index = currentItems.indexWhere((item) => item.menuItemId == menuItemId);
      
      if (index >= 0) {
        currentItems.removeAt(index);
        
        if (currentItems.isEmpty) {
          currentGroups.removeAt(i);
        } else {
          currentGroups[i] = group.copyWith(items: currentItems);
        }
        break; // Assuming menuItemId is unique across cart
      }
    }

    if (currentGroups.isEmpty) {
      await clearCart();
    } else {
      final newCart = CartEntity(merchantGroups: currentGroups);
      _setState(CartLoaded(newCart));
      await _saveCart(SaveCartParams(cart: newCart));
    }
  }

  Future<void> increaseQuantity(String menuItemId) async {
    if (cart == null) return;

    List<MerchantCartGroup> currentGroups = List.from(cart!.merchantGroups);

    for (int i = 0; i < currentGroups.length; i++) {
      final group = currentGroups[i];
      final currentItems = List<CartItemEntity>.from(group.items);
      final index = currentItems.indexWhere((item) => item.menuItemId == menuItemId);
      
      if (index >= 0) {
        final existing = currentItems[index];
        currentItems[index] = existing.copyWith(quantity: existing.quantity + 1);
        currentGroups[i] = group.copyWith(items: currentItems);
        
        final newCart = CartEntity(merchantGroups: currentGroups);
        _setState(CartLoaded(newCart));
        await _saveCart(SaveCartParams(cart: newCart));
        return;
      }
    }
  }

  Future<void> decreaseQuantity(String menuItemId) async {
    if (cart == null) return;

    List<MerchantCartGroup> currentGroups = List.from(cart!.merchantGroups);

    for (int i = 0; i < currentGroups.length; i++) {
      final group = currentGroups[i];
      final currentItems = List<CartItemEntity>.from(group.items);
      final index = currentItems.indexWhere((item) => item.menuItemId == menuItemId);
      
      if (index >= 0) {
        final existing = currentItems[index];
        if (existing.quantity > 1) {
          currentItems[index] = existing.copyWith(quantity: existing.quantity - 1);
          currentGroups[i] = group.copyWith(items: currentItems);
          
          final newCart = CartEntity(merchantGroups: currentGroups);
          _setState(CartLoaded(newCart));
          await _saveCart(SaveCartParams(cart: newCart));
        } else {
          await removeItem(menuItemId);
        }
        return;
      }
    }
  }

  Future<void> clearCart() async {
    _setState(const CartEmpty());
    final result = await _clearCart(const NoParams());
    result.fold(
      (failure) {
        AppLogger.error('Failed to clear cart', tag: _tag);
        _setState(CartError(failure));
      },
      (_) {},
    );
  }

  int getQuantity(String menuItemId) {
    if (cart == null) return 0;
    
    for (var group in cart!.merchantGroups) {
      final index = group.items.indexWhere((i) => i.menuItemId == menuItemId);
      if (index >= 0) return group.items[index].quantity;
    }
    return 0;
  }

  void _setState(CartState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
