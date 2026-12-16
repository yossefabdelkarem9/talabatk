import 'package:dartz/dartz.dart';
import '../../core/cache/local_cache_service.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../models/restaurant_model.dart';
import '../services/firestore_service.dart';

/// Firestore + SharedPreferences implementation of [RestaurantRepository].
///
/// ─── Search Note ─────────────────────────────────────────────────────────
/// Firestore does not support full-text search natively.
/// [searchRestaurants] uses client-side substring matching on [name].
/// Production upgrade path: Algolia Search integration.
class RestaurantRepositoryImpl implements RestaurantRepository {
  RestaurantRepositoryImpl({
    required FirestoreService firestoreService,
    required LocalCacheService cache,
  })  : _db = firestoreService,
        _cache = cache;

  final FirestoreService _db;
  final LocalCacheService _cache;

  static const String _collection = 'merchants';
  static const String _tag = 'RestaurantRepositoryImpl';

  // ─── getRestaurants ───────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<RestaurantEntity>>> getRestaurants({
    String? categoryId,
  }) async {
    AppLogger.debug('getRestaurants(categoryId: $categoryId)', tag: _tag);
    final result = await _db.getCollection(
      collection: _collection,
      queryBuilder: (ref) {
        var q = ref.where('isApproved', isEqualTo: true);
        if (categoryId != null) {
          q = q.where('storeType', isEqualTo: categoryId);
        }
        return q;
      },
    );
    return result.fold(
      Left.new,
      (docs) => Right(
        docs.map<RestaurantEntity>(RestaurantModel.fromMap).toList(),
      ),
    );
  }

  // ─── getRestaurantById ────────────────────────────────────────────────

  @override
  Future<Either<Failure, RestaurantEntity>> getRestaurantById(
    String id,
  ) async {
    AppLogger.debug('getRestaurantById($id)', tag: _tag);
    final result = await _db.getDocument(
      collection: _collection,
      docId: id,
    );
    return result.fold(
      Left.new,
      (data) {
        if (data == null) {
          return Left(FirestoreFailure.notFound());
        }
        return Right(RestaurantModel.fromMap({'id': id, ...data}));
      },
    );
  }

  // ─── searchRestaurants ────────────────────────────────────────────────
  //
  // NOTE: Firestore does not support full-text search natively.
  // This implementation fetches all restaurants and filters client-side
  // on the Arabic name field.
  // Production upgrade path: Algolia Search integration.

  @override
  Future<Either<Failure, List<RestaurantEntity>>> searchRestaurants(
    String query,
  ) async {
    if (query.trim().isEmpty) return const Right([]);
    AppLogger.debug('searchRestaurants(query: $query)', tag: _tag);

    final result = await _db.getCollection(collection: _collection);
    return result.fold(
      Left.new,
      (docs) {
        final lowerQuery = query.toLowerCase().trim();
        final matches = docs
            .map<RestaurantEntity>(RestaurantModel.fromMap)
            .where(
              (r) => r.name.toLowerCase().contains(lowerQuery),
            )
            .toList();
        AppLogger.debug(
          'Search "$query" → ${matches.length} results',
          tag: _tag,
        );
        return Right(matches);
      },
    );
  }

  // ─── getPopularRestaurants ────────────────────────────────────────────

  @override
  Future<Either<Failure, List<RestaurantEntity>>> getPopularRestaurants({
    int limit = 10,
  }) async {
    AppLogger.debug('getPopularRestaurants(limit: $limit)', tag: _tag);

    // Cache-first: serve if fresh (≤ 10 min)
    final cached = _cache.loadPopularRestaurants();
    if (cached != null) {
      AppLogger.debug(
        'Cache hit: ${cached.length} popular restaurants',
        tag: _tag,
      );
      _fetchAndCachePopular(limit); // refresh in background
      return Right(cached.take(limit).toList());
    }

    return _fetchAndCachePopular(limit);
  }

  Future<Either<Failure, List<RestaurantEntity>>> _fetchAndCachePopular(
    int limit,
  ) async {
    final result = await _db.getCollection(
      collection: _collection,
      queryBuilder: (ref) => ref
          .where('isApproved', isEqualTo: true)
          .where('isOpen', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit),
    );
    return result.fold(
      Left.new,
      (docs) {
        final List<RestaurantEntity> list = docs.map<RestaurantEntity>(RestaurantModel.fromMap).toList();
        _cache.savePopularRestaurants(list); // fire and forget
        AppLogger.debug(
          'Fetched ${list.length} popular restaurants',
          tag: _tag,
        );
        return Right(list);
      },
    );
  }

  // ─── watchRestaurants ─────────────────────────────────────────────────

  @override
  Stream<Either<Failure, List<RestaurantEntity>>> watchRestaurants({
    String? categoryId,
  }) {
    AppLogger.debug('watchRestaurants(categoryId: $categoryId)', tag: _tag);
    return _db
        .streamCollection(
          collection: _collection,
          queryBuilder: (ref) {
            var q = ref.where('isApproved', isEqualTo: true);
            if (categoryId != null) {
              q = q.where('storeType', isEqualTo: categoryId);
            }
            return q;
          },
        )
        .map(
          (docs) => Right<Failure, List<RestaurantEntity>>(
            docs.map<RestaurantEntity>(RestaurantModel.fromMap).toList(),
          ),
        );
  }
}
