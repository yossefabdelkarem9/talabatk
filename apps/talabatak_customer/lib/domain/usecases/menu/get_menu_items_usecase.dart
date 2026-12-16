import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/menu_item_entity.dart';
import '../../repositories/menu_item_repository.dart';

/// Fetch all menu items for [restaurantId] (one-time read).
class GetMenuItemsUseCase {
  const GetMenuItemsUseCase(this._repository);
  final MenuItemRepository _repository;

  Future<Either<Failure, List<MenuItemEntity>>> call(String restaurantId) =>
      _repository.getMenuItems(restaurantId);
}
