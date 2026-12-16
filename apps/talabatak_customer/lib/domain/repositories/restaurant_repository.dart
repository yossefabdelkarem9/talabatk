import 'package:dartz/dartz.dart';
import '../entities/restaurant_entity.dart';
import '../../core/errors/failures.dart';

/// Abstract contract for restaurant data access.
///
/// Implemented by [RestaurantRepositoryImpl] in the data layer.
/// All methods return [Either<Failure, T>] — callers never throw.
abstract class RestaurantRepository {
  /// Fetch all restaurants, optionally filtered by [categoryId].
  ///
  /// When [categoryId] is provided, returns only restaurants whose
  /// [RestaurantEntity.categoryIds] contains that ID.
  Future<Either<Failure, List<RestaurantEntity>>> getRestaurants({
    String? categoryId,
  });

  /// Fetch a single restaurant by [id].
  ///
  /// Returns [FirestoreFailure.notFound] if no document exists.
  Future<Either<Failure, RestaurantEntity>> getRestaurantById(String id);

  /// Client-side text search across restaurant names.
  ///
  /// NOTE: Firestore does not support full-text search natively.
  /// This implementation filters client-side on [query].
  /// Production upgrade path: Algolia Search integration.
  Future<Either<Failure, List<RestaurantEntity>>> searchRestaurants(
    String query,
  );

  /// Fetch top-rated restaurants ordered by rating descending.
  ///
  /// [limit] controls the maximum result count (default 10).
  /// Results are cached for 10 minutes (TTL).
  Future<Either<Failure, List<RestaurantEntity>>> getPopularRestaurants({
    int limit = 10,
  });

  /// Real-time stream of restaurants, optionally filtered by [categoryId].
  Stream<Either<Failure, List<RestaurantEntity>>> watchRestaurants({
    String? categoryId,
  });
}
