import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';

/// Fetch all active categories from the repository.
///
/// Uses cached data (TTL 30 min) when available.
class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  Future<Either<Failure, List<CategoryEntity>>> call() =>
      _repository.getCategories();
}
