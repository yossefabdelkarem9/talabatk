import 'package:dartz/dartz.dart';
import '../../core/cache/local_cache_service.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

/// Firestore + SharedPreferences implementation of [CategoryRepository].
///
/// ─── Cache Strategy ─────────────────────────────────────────────────────
/// getCategories():
///   1. Check LocalCacheService — serve cached list if fresh (≤ 30 min)
///   2. Fetch from Firestore
///   3. Persist to cache for next call
///   4. Return fetched list
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({
    required FirestoreService firestoreService,
    required LocalCacheService cache,
  })  : _db = firestoreService,
        _cache = cache;

  final FirestoreService _db;
  final LocalCacheService _cache;

  static const String _collection = 'categories';
  static const String _tag = 'CategoryRepositoryImpl';

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    AppLogger.debug('getCategories()', tag: _tag);

    // 1. Cache-first: serve stale-while-revalidate
    final cached = _cache.loadCategories();
    if (cached != null) {
      AppLogger.debug('Returning ${cached.length} cached categories', tag: _tag);
      // Refresh cache in background — don't await
      _fetchAndCache();
      return Right(cached);
    }

    // 2. Cache miss — fetch from Firestore
    return _fetchAndCache();
  }

  Future<Either<Failure, List<CategoryEntity>>> _fetchAndCache() async {
    final result = await _db.getCollection(
      collection: _collection,
      queryBuilder: (ref) =>
          ref.where('isActive', isEqualTo: true).orderBy('sortOrder'),
    );

    return result.fold(
      (failure) {
        AppLogger.error('getCategories failed', tag: _tag);
        return Left(failure);
      },
      (docs) {
        final List<CategoryEntity> categories = docs
            .map<CategoryEntity>((data) => CategoryModel.fromMap(data))
            .toList();
        // Persist to cache (fire and forget)
        _cache.saveCategories(categories);
        AppLogger.debug('Fetched ${categories.length} categories', tag: _tag);
        return Right(categories);
      },
    );
  }

  @override
  Stream<Either<Failure, List<CategoryEntity>>> watchCategories() {
    AppLogger.debug('watchCategories()', tag: _tag);
    return _db
        .streamCollection(
          collection: _collection,
          queryBuilder: (ref) =>
              ref.where('isActive', isEqualTo: true).orderBy('sortOrder'),
        )
        .map((docs) {
          final List<CategoryEntity> categories = docs
              .map<CategoryEntity>((data) => CategoryModel.fromMap(data))
              .toList();
          return Right<Failure, List<CategoryEntity>>(categories);
        });
  }
}
