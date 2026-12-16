import 'package:equatable/equatable.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../core/errors/failures.dart';

/// Sealed state hierarchy for the restaurants feature.
///
/// ─── State Machine ─────────────────────────────────────────────────────
/// RestaurantInitial
///   ↓ initialize()
/// RestaurantLoading
///   ↓ stream emits
/// RestaurantLoaded ← real-time updates
///   ↓ filterByCategory / search
/// RestaurantSearching
///   ↓ results arrive
/// RestaurantSearchResult
///   ↓ clearSearch()
/// RestaurantLoaded (restored)
///   ↓ loadRestaurantDetail()
/// RestaurantDetailLoading
///   ↓ result arrives
/// RestaurantDetailLoaded
sealed class RestaurantState extends Equatable {
  const RestaurantState();
}

/// Initial state before any data is loaded.
final class RestaurantInitial extends RestaurantState {
  const RestaurantInitial();
  @override
  List<Object?> get props => [];
}

/// Data is being fetched (initial load).
final class RestaurantLoading extends RestaurantState {
  const RestaurantLoading();
  @override
  List<Object?> get props => [];
}

/// Restaurants loaded. Holds the full feed and popular list.
final class RestaurantLoaded extends RestaurantState {
  const RestaurantLoaded({
    required this.restaurants,
    required this.popularRestaurants,
    this.selectedCategoryId,
  });

  final List<RestaurantEntity> restaurants;
  final List<RestaurantEntity> popularRestaurants;

  /// Currently active category filter (null = show all).
  final String? selectedCategoryId;

  bool get isEmpty => restaurants.isEmpty;
  bool get hasFilter => selectedCategoryId != null;

  @override
  List<Object?> get props => [
        restaurants,
        popularRestaurants,
        selectedCategoryId,
      ];
}

/// A text search is in progress (debounce timer active).
final class RestaurantSearching extends RestaurantState {
  const RestaurantSearching({required this.query});
  final String query;
  @override
  List<Object?> get props => [query];
}

/// Search completed — results are available.
final class RestaurantSearchResult extends RestaurantState {
  const RestaurantSearchResult({
    required this.results,
    required this.query,
  });

  final List<RestaurantEntity> results;
  final String query;

  bool get isEmpty => results.isEmpty;

  @override
  List<Object?> get props => [results, query];
}

/// A single restaurant detail is being fetched.
final class RestaurantDetailLoading extends RestaurantState {
  const RestaurantDetailLoading();
  @override
  List<Object?> get props => [];
}

/// A single restaurant detail is loaded.
final class RestaurantDetailLoaded extends RestaurantState {
  const RestaurantDetailLoaded({required this.restaurant});
  final RestaurantEntity restaurant;
  @override
  List<Object?> get props => [restaurant];
}

/// An operation failed.
final class RestaurantError extends RestaurantState {
  const RestaurantError({
    required this.failure,
    this.previousRestaurants,
    this.previousPopular,
  });

  final Failure failure;
  final List<RestaurantEntity>? previousRestaurants;
  final List<RestaurantEntity>? previousPopular;

  String get message => failure.message;
  bool get hasPreviousData => previousRestaurants != null;

  @override
  List<Object?> get props => [failure, previousRestaurants, previousPopular];
}

/// Device is offline with no cached data.
final class RestaurantOffline extends RestaurantState {
  const RestaurantOffline();
  @override
  List<Object?> get props => [];
}
