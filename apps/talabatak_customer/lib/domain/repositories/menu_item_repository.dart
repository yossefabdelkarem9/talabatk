import 'package:dartz/dartz.dart';
import '../entities/menu_item_entity.dart';
import '../../core/errors/failures.dart';

/// Abstract contract for menu item data access.
///
/// Menu items are stored as a sub-collection:
///   restaurants/{restaurantId}/menu_items/{itemId}
///
/// Implemented by [MenuItemRepositoryImpl] in the data layer.
abstract class MenuItemRepository {
  /// Fetch all menu items for [restaurantId], ordered by [sortOrder].
  ///
  /// Returns a flat list — grouping by categoryId is a presentation concern.
  Future<Either<Failure, List<MenuItemEntity>>> getMenuItems(
    String restaurantId,
  );

  /// Real-time stream of menu items for [restaurantId].
  ///
  /// Emits whenever the menu_items sub-collection changes.
  Stream<Either<Failure, List<MenuItemEntity>>> watchMenuItems(
    String restaurantId,
  );
}
