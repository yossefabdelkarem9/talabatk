import 'package:dartz/dartz.dart';
import '../entities/category_entity.dart';
import '../../core/errors/failures.dart';

/// Abstract contract for category data access.
///
/// Implemented by [CategoryRepositoryImpl] in the data layer.
/// All methods return [Either<Failure, T>] — callers never throw.
abstract class CategoryRepository {
  /// Fetch all active categories ordered by [CategoryEntity.sortOrder].
  ///
  /// Tries local cache first (TTL 30 min), falls back to Firestore.
  Future<Either<Failure, List<CategoryEntity>>> getCategories();

  /// Real-time stream of the categories collection.
  ///
  /// Emits whenever the Firestore categories collection changes.
  Stream<Either<Failure, List<CategoryEntity>>> watchCategories();
}
