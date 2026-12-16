import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/menu_item_entity.dart';
import '../../repositories/menu_item_repository.dart';

/// Real-time stream of menu items for [restaurantId].
class WatchMenuItemsUseCase {
  const WatchMenuItemsUseCase(this._repository);
  final MenuItemRepository _repository;

  Stream<Either<Failure, List<MenuItemEntity>>> call(String restaurantId) =>
      _repository.watchMenuItems(restaurantId);
}
