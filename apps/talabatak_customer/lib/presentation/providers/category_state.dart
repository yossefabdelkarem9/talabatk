import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';
import '../../core/errors/failures.dart';

/// Sealed state hierarchy for the categories feature.
sealed class CategoryState extends Equatable {
  const CategoryState();
}

/// Initial state before any data is loaded.
final class CategoryInitial extends CategoryState {
  const CategoryInitial();
  @override
  List<Object?> get props => [];
}

/// Categories are being fetched from Firestore.
final class CategoryLoading extends CategoryState {
  const CategoryLoading();
  @override
  List<Object?> get props => [];
}

/// Categories loaded successfully.
final class CategoryLoaded extends CategoryState {
  const CategoryLoaded({required this.categories});

  final List<CategoryEntity> categories;

  bool get isEmpty => categories.isEmpty;

  @override
  List<Object?> get props => [categories];
}

/// Fetch operation failed.
final class CategoryError extends CategoryState {
  const CategoryError({required this.failure, this.previousCategories});

  final Failure failure;

  /// Previously loaded list — show stale data while surfacing error.
  final List<CategoryEntity>? previousCategories;

  String get message => failure.message;
  bool get hasPreviousData => previousCategories != null;

  @override
  List<Object?> get props => [failure, previousCategories];
}

/// Device is offline and no cached data is available.
final class CategoryOffline extends CategoryState {
  const CategoryOffline();
  @override
  List<Object?> get props => [];
}
