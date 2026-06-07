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

  /// Checks if adding a new item from [restaurantId] is allowed.
  /// Returns false if there are items from a different restaurant.
  bool canAddItem(String restaurantId) {
    if (cart == null || cart!.isEmpty) return true;
    return cart!.restaurantId == restaurantId;
  }

  Future<void> addItem({
    required CartItemEntity item,
    required String restaurantName,
    String? restaurantImage,
  }) async {
    List<CartItemEntity> currentItems = [];
    CartEntity newCart;

    if (cart != null && !cart!.isEmpty) {
      if (cart!.restaurantId != item.restaurantId) {
        AppLogger.warning(
            'Cannot add item from different restaurant. Must clear first.',
            tag: _tag);
        return;
      }
      currentItems = List.from(cart!.items);
      
      final index = currentItems.indexWhere((i) => i.menuItemId == item.menuItemId);
      if (index >= 0) {
        final existing = currentItems[index];
        currentItems[index] = existing.copyWith(quantity: existing.quantity + item.quantity);
      } else {
        currentItems.add(item);
      }

      newCart = cart!.copyWith(items: currentItems);
    } else {
      currentItems.add(item);
      newCart = CartEntity(
        restaurantId: item.restaurantId,
        restaurantName: restaurantName,
        restaurantImage: restaurantImage,
        items: currentItems,
        deliveryFee: 15.0, // Fixed fee or fetched from restaurant details
        taxes: 0.0,
      );
    }

    _setState(CartLoaded(newCart));
    await _saveCart(SaveCartParams(cart: newCart));
  }

  Future<void> removeItem(String menuItemId) async {
    if (cart == null) return;
    
    final currentItems = List<CartItemEntity>.from(cart!.items);
    currentItems.removeWhere((i) => i.menuItemId == menuItemId);

    if (currentItems.isEmpty) {
      await clearCart();
    } else {
      final newCart = cart!.copyWith(items: currentItems);
      _setState(CartLoaded(newCart));
      await _saveCart(SaveCartParams(cart: newCart));
    }
  }

  Future<void> increaseQuantity(String menuItemId) async {
    if (cart == null) return;
    
    final currentItems = List<CartItemEntity>.from(cart!.items);
    final index = currentItems.indexWhere((i) => i.menuItemId == menuItemId);
    if (index >= 0) {
      final existing = currentItems[index];
      currentItems[index] = existing.copyWith(quantity: existing.quantity + 1);
      final newCart = cart!.copyWith(items: currentItems);
      _setState(CartLoaded(newCart));
      await _saveCart(SaveCartParams(cart: newCart));
    }
  }

  Future<void> decreaseQuantity(String menuItemId) async {
    if (cart == null) return;
    
    final currentItems = List<CartItemEntity>.from(cart!.items);
    final index = currentItems.indexWhere((i) => i.menuItemId == menuItemId);
    if (index >= 0) {
      final existing = currentItems[index];
      if (existing.quantity > 1) {
        currentItems[index] = existing.copyWith(quantity: existing.quantity - 1);
        final newCart = cart!.copyWith(items: currentItems);
        _setState(CartLoaded(newCart));
        await _saveCart(SaveCartParams(cart: newCart));
      } else {
        await removeItem(menuItemId);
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
    final index = cart!.items.indexWhere((i) => i.menuItemId == menuItemId);
    if (index >= 0) return cart!.items[index].quantity;
    return 0;
  }

  void _setState(CartState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
