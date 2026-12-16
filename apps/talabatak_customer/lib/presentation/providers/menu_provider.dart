import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../../domain/usecases/menu/watch_menu_items_usecase.dart';
import 'menu_state.dart';

/// State management for menu items of a single restaurant.
///
/// Subscribes to the menu_items sub-collection in real-time and exposes
/// a pre-grouped map for efficient section rendering in [RestaurantDetailsScreen].
class MenuProvider extends ChangeNotifier {
  MenuProvider({required WatchMenuItemsUseCase watchMenuItems})
      : _watchMenuItems = watchMenuItems;

  final WatchMenuItemsUseCase _watchMenuItems;

  static const String _tag = 'MenuProvider';

  MenuState _state = const MenuInitial();
  MenuState get state => _state;

  StreamSubscription<dynamic>? _subscription;
  String? _currentRestaurantId;

  // ─── Convenience Getters ─────────────────────────────────────────────

  bool get isLoading => _state is MenuLoading;

  List<MenuItemEntity> get items => switch (_state) {
        MenuLoaded s => s.items,
        _ => [],
      };

  Map<String, List<MenuItemEntity>> get groupedByCategory => switch (_state) {
        MenuLoaded s => s.groupedByCategory,
        _ => {},
      };

  /// All unique category IDs present in the current menu.
  List<String> get categoryIds => groupedByCategory.keys.toList();

  // ─── Lifecycle ───────────────────────────────────────────────────────

  /// Start real-time subscription for [restaurantId].
  ///
  /// Safe to call when navigating to a new restaurant — cancels the
  /// previous subscription automatically.
  void loadMenu(String restaurantId) {
    if (_currentRestaurantId == restaurantId && _subscription != null) return;
    AppLogger.debug('loadMenu($restaurantId)', tag: _tag);
    _currentRestaurantId = restaurantId;
    _setState(const MenuLoading());
    _subscribe(restaurantId);
  }

  void _subscribe(String restaurantId) {
    _subscription?.cancel();
    _subscription = _watchMenuItems.call(restaurantId).listen(
      (result) {
        result.fold(
          (failure) {
            AppLogger.error(
              'watchMenuItems failure for $restaurantId',
              tag: _tag,
            );
            _setState(MenuError(failure: failure));
          },
          (list) {
            final grouped = _groupByCategory(list);
            _setState(MenuLoaded(items: list, groupedByCategory: grouped));
          },
        );
      },
      onError: (Object error) {
        AppLogger.error(
          'watchMenuItems stream error',
          tag: _tag,
          error: error,
        );
        _setState(MenuError(failure: FirestoreFailure.unknown()));
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _currentRestaurantId = null;
    super.dispose();
  }

  // ─── Private ─────────────────────────────────────────────────────────

  /// Group a flat list of menu items by their categoryId.
  Map<String, List<MenuItemEntity>> _groupByCategory(
    List<MenuItemEntity> items,
  ) {
    final grouped = <String, List<MenuItemEntity>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.categoryId, () => []).add(item);
    }
    return grouped;
  }

  void _setState(MenuState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
