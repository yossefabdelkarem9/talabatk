import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../../domain/repositories/menu_item_repository.dart';
import '../models/menu_item_model.dart';
import '../services/firestore_service.dart';

/// Firestore implementation of [MenuItemRepository].
///
/// Menu items live in the sub-collection:
///   restaurants/{restaurantId}/menu_items/{itemId}
///
/// Items are fetched/watched ordered by [sortOrder] ascending, then
/// grouped by categoryId in the presentation layer.
class MenuItemRepositoryImpl implements MenuItemRepository {
  MenuItemRepositoryImpl({required FirestoreService firestoreService})
      : _db = firestoreService;

  final FirestoreService _db;

  static const String _parentCollection = 'merchants';
  static const String _subCollection = 'products';
  static const String _tag = 'MenuItemRepositoryImpl';

  @override
  Future<Either<Failure, List<MenuItemEntity>>> getMenuItems(
    String restaurantId,
  ) async {
    AppLogger.debug('getMenuItems($restaurantId)', tag: _tag);
    try {
      final snapshot = await _db.instance
          .collection(_parentCollection)
          .doc(restaurantId)
          .collection(_subCollection)
          .get();

      final List<MenuItemEntity> items = snapshot.docs
          .map<MenuItemEntity>(
            (doc) => MenuItemModel.fromFirestore(
              doc.data(),
              doc.id,
              restaurantId,
            ),
          )
          .toList();
      AppLogger.debug(
        'Fetched ${items.length} menu items for $restaurantId',
        tag: _tag,
      );
      return Right(items);
    } catch (e, stack) {
      AppLogger.error(
        'getMenuItems failed for $restaurantId',
        tag: _tag,
        error: e,
        stackTrace: stack,
      );
      return Left(FirestoreFailure.unknown());
    }
  }

  @override
  Stream<Either<Failure, List<MenuItemEntity>>> watchMenuItems(
    String restaurantId,
  ) {
    AppLogger.debug('watchMenuItems($restaurantId)', tag: _tag);
    return _db
        .streamSubCollection(
          parentCollection: _parentCollection,
          parentId: restaurantId,
          subCollection: _subCollection,
          queryBuilder: null,
        )
        .map(
          (docs) => Right<Failure, List<MenuItemEntity>>(
            docs
                .map<MenuItemEntity>(
                  (data) => MenuItemModel.fromFirestore(
                    data,
                    data['id'] as String? ?? '',
                    restaurantId,
                  ),
                )
                .toList(),
          ),
        );
  }
}
