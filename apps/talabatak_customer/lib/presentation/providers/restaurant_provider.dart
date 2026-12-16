import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../domain/usecases/restaurant/get_popular_restaurants_usecase.dart';
import '../../domain/usecases/restaurant/get_restaurant_by_id_usecase.dart';
import '../../domain/usecases/restaurant/search_restaurants_usecase.dart';
import '../../domain/usecases/restaurant/watch_restaurants_usecase.dart';
import 'restaurant_state.dart';

/// State management for the restaurants module.
///
/// ─── State Machine ──────────────────────────────────────────────────────
/// RestaurantInitial → RestaurantLoading → RestaurantLoaded
///   filterByCategory()  → RestaurantLoaded (new subscription)
///   search()            → RestaurantSearching → RestaurantSearchResult
///   clearSearch()       → RestaurantLoaded (restored)
///   loadDetail()        → RestaurantDetailLoading → RestaurantDetailLoaded
///   error               → RestaurantError
///
/// ─── Search Debounce ────────────────────────────────────────────────────
/// [search] debounces 400 ms before triggering [SearchRestaurantsUseCase].
class RestaurantProvider extends ChangeNotifier {
  RestaurantProvider({
    required GetPopularRestaurantsUseCase getPopularRestaurants,
    required GetRestaurantByIdUseCase getRestaurantById,
    required SearchRestaurantsUseCase searchRestaurants,
    required WatchRestaurantsUseCase watchRestaurants,
  })  : _getPopular = getPopularRestaurants,
        _getById = getRestaurantById,
        _search = searchRestaurants,
        _watchRestaurants = watchRestaurants;

  final GetPopularRestaurantsUseCase _getPopular;
  final GetRestaurantByIdUseCase _getById;
  final SearchRestaurantsUseCase _search;
  final WatchRestaurantsUseCase _watchRestaurants;

  static const String _tag = 'RestaurantProvider';
  static const _searchDebounce = Duration(milliseconds: 400);

  RestaurantState _state = const RestaurantInitial();
  RestaurantState get state => _state;

  StreamSubscription<dynamic>? _restaurantSubscription;
  Timer? _debounceTimer;
  bool _initialized = false;

  // Cached lists for state restoration
  List<RestaurantEntity> _restaurants = [];
  List<RestaurantEntity> _popularRestaurants = [];
  String? _selectedCategoryId;

  // ─── Convenience Getters ─────────────────────────────────────────────

  bool get isLoading =>
      _state is RestaurantLoading || _state is RestaurantDetailLoading;

  bool get isSearching => _state is RestaurantSearching;

  List<RestaurantEntity> get restaurants => switch (_state) {
        RestaurantLoaded s => s.restaurants,
        RestaurantError s => s.previousRestaurants ?? [],
        _ => _restaurants,
      };

  List<RestaurantEntity> get popularRestaurants => switch (_state) {
        RestaurantLoaded s => s.popularRestaurants,
        RestaurantError s => s.previousPopular ?? [],
        _ => _popularRestaurants,
      };

  List<RestaurantEntity> get searchResults => switch (_state) {
        RestaurantSearchResult s => s.results,
        _ => [],
      };

  RestaurantEntity? get currentRestaurant => switch (_state) {
        RestaurantDetailLoaded s => s.restaurant,
        _ => null,
      };

  String? get selectedCategoryId => _selectedCategoryId;

  // ─── Lifecycle ───────────────────────────────────────────────────────

  /// Initialize: load popular restaurants + subscribe to all-restaurants stream.
  ///
  /// Safe to call multiple times — only runs once.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    AppLogger.debug('initialize()', tag: _tag);
    _setState(const RestaurantLoading());

    // Load popular in parallel with stream subscription
    final popularResult = await _getPopular.call(
      const GetPopularRestaurantsParams(),
    );
    popularResult.fold(
      (_) {},
      (list) => _popularRestaurants = list,
    );

    // Start real-time stream for all restaurants
    _subscribeToRestaurants(categoryId: null);
  }

  void _subscribeToRestaurants({String? categoryId}) {
    _restaurantSubscription?.cancel();
    _restaurantSubscription = _watchRestaurants
        .call(WatchRestaurantsParams(categoryId: categoryId))
        .listen(
      (result) {
        result.fold(
          (failure) {
            AppLogger.error('watchRestaurants failure', tag: _tag);
            _setState(RestaurantError(
              failure: failure,
              previousRestaurants:
                  _restaurants.isEmpty ? null : _restaurants,
              previousPopular:
                  _popularRestaurants.isEmpty ? null : _popularRestaurants,
            ));
          },
          (list) {
            _restaurants = list;
            _setState(RestaurantLoaded(
              restaurants: list,
              popularRestaurants: _popularRestaurants,
              selectedCategoryId: _selectedCategoryId,
            ));
          },
        );
      },
      onError: (Object error) {
        AppLogger.error(
          'watchRestaurants stream error',
          tag: _tag,
          error: error,
        );
        _setState(RestaurantError(
          failure: FirestoreFailure.unknown(),
          previousRestaurants:
              _restaurants.isEmpty ? null : _restaurants,
          previousPopular:
              _popularRestaurants.isEmpty ? null : _popularRestaurants,
        ));
      },
    );
  }

  // ─── Category Filter ─────────────────────────────────────────────────

  /// Filter restaurants by [categoryId].
  /// Pass null to show all restaurants.
  void filterByCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    AppLogger.debug('filterByCategory($categoryId)', tag: _tag);
    _selectedCategoryId = categoryId;
    clearSearch();
    _subscribeToRestaurants(categoryId: categoryId);
  }

  // ─── Search ──────────────────────────────────────────────────────────

  /// Debounced search — triggers 400 ms after the last call.
  void search(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }
    _setState(RestaurantSearching(query: query));
    _debounceTimer = Timer(_searchDebounce, () => _executeSearch(query));
  }

  Future<void> _executeSearch(String query) async {
    AppLogger.debug('_executeSearch("$query")', tag: _tag);
    final result = await _search.call(
      SearchRestaurantsParams(query: query),
    );
    result.fold(
      (failure) => _setState(RestaurantError(failure: failure)),
      (results) => _setState(
        RestaurantSearchResult(results: results, query: query),
      ),
    );
  }

  /// Clear search and restore the feed view.
  void clearSearch() {
    _debounceTimer?.cancel();
    _setState(RestaurantLoaded(
      restaurants: _restaurants,
      popularRestaurants: _popularRestaurants,
      selectedCategoryId: _selectedCategoryId,
    ));
  }

  // ─── Restaurant Detail ───────────────────────────────────────────────

  /// Load a single restaurant's full detail by [id].
  Future<void> loadRestaurantDetail(String id) async {
    AppLogger.debug('loadRestaurantDetail($id)', tag: _tag);
    _setState(const RestaurantDetailLoading());
    final result = await _getById.call(id);
    result.fold(
      (failure) => _setState(RestaurantError(failure: failure)),
      (restaurant) =>
          _setState(RestaurantDetailLoaded(restaurant: restaurant)),
    );
  }

  // ─── Refresh ─────────────────────────────────────────────────────────

  /// Refresh popular restaurants and re-subscribe to stream.
  Future<void> refresh() async {
    AppLogger.debug('refresh()', tag: _tag);
    final popularResult = await _getPopular.call(
      const GetPopularRestaurantsParams(),
    );
    popularResult.fold(
      (_) {},
      (list) => _popularRestaurants = list,
    );
    _subscribeToRestaurants(categoryId: _selectedCategoryId);
  }

  // ─── Dispose ─────────────────────────────────────────────────────────

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _restaurantSubscription?.cancel();
    _restaurantSubscription = null;
    _initialized = false;
    super.dispose();
  }

  // ─── Private ─────────────────────────────────────────────────────────

  void _setState(RestaurantState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
