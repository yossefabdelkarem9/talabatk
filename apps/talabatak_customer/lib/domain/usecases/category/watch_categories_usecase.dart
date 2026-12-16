import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/category_entity.dart';
import '../../repositories/category_repository.dart';

/// Real-time stream of all categories.
class WatchCategoriesUseCase {
  const WatchCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  Stream<Either<Failure, List<CategoryEntity>>> call() =>
      _repository.watchCategories();
}
