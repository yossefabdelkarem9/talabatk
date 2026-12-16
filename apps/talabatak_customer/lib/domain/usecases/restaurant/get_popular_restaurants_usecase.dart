import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/restaurant_entity.dart';
import '../../repositories/restaurant_repository.dart';

class GetPopularRestaurantsParams {
  const GetPopularRestaurantsParams({this.limit = 10});
  final int limit;
}

/// Fetch top-rated popular restaurants.
///
/// Returns at most [limit] results ordered by rating descending.
/// Uses SharedPreferences cache with 10-minute TTL.
class GetPopularRestaurantsUseCase {
  const GetPopularRestaurantsUseCase(this._repository);
  final RestaurantRepository _repository;

  Future<Either<Failure, List<RestaurantEntity>>> call(
    GetPopularRestaurantsParams params,
  ) =>
      _repository.getPopularRestaurants(limit: params.limit);
}
