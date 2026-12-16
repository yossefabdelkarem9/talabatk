import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/restaurant_entity.dart';
import '../../repositories/restaurant_repository.dart';

class GetRestaurantsParams {
  const GetRestaurantsParams({this.categoryId});

  /// When non-null, results are filtered to this category.
  final String? categoryId;
}

/// Fetch all restaurants, optionally filtered by category.
class GetRestaurantsUseCase {
  const GetRestaurantsUseCase(this._repository);
  final RestaurantRepository _repository;

  Future<Either<Failure, List<RestaurantEntity>>> call(
    GetRestaurantsParams params,
  ) =>
      _repository.getRestaurants(categoryId: params.categoryId);
}
