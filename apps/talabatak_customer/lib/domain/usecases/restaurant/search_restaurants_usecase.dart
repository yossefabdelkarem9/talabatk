import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/restaurant_entity.dart';
import '../../repositories/restaurant_repository.dart';

class SearchRestaurantsParams {
  const SearchRestaurantsParams({required this.query});
  final String query;
}

/// Search restaurants by name using client-side filtering.
///
/// NOTE: Firestore does not support full-text search natively.
/// This delegates to client-side substring matching on [RestaurantEntity.name].
/// Production upgrade path: Algolia Search integration.
class SearchRestaurantsUseCase {
  const SearchRestaurantsUseCase(this._repository);
  final RestaurantRepository _repository;

  Future<Either<Failure, List<RestaurantEntity>>> call(
    SearchRestaurantsParams params,
  ) =>
      _repository.searchRestaurants(params.query);
}
