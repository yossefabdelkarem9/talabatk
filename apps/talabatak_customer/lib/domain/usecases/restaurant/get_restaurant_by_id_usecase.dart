import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/restaurant_entity.dart';
import '../../repositories/restaurant_repository.dart';

/// Fetch a single restaurant by its Firestore document ID.
class GetRestaurantByIdUseCase {
  const GetRestaurantByIdUseCase(this._repository);
  final RestaurantRepository _repository;

  Future<Either<Failure, RestaurantEntity>> call(String id) =>
      _repository.getRestaurantById(id);
}
