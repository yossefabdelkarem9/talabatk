import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/restaurant_entity.dart';
import '../../repositories/restaurant_repository.dart';

class WatchRestaurantsParams {
  const WatchRestaurantsParams({this.categoryId});
  final String? categoryId;
}

/// Real-time stream of restaurants, optionally filtered by category.
class WatchRestaurantsUseCase {
  const WatchRestaurantsUseCase(this._repository);
  final RestaurantRepository _repository;

  Stream<Either<Failure, List<RestaurantEntity>>> call(
    WatchRestaurantsParams params,
  ) =>
      _repository.watchRestaurants(categoryId: params.categoryId);
}
