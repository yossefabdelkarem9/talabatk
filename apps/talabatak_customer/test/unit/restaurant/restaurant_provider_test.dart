import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/domain/entities/restaurant_entity.dart';
import 'package:talabatak_customer/domain/usecases/restaurant/get_popular_restaurants_usecase.dart';
import 'package:talabatak_customer/domain/usecases/restaurant/get_restaurant_by_id_usecase.dart';
import 'package:talabatak_customer/domain/usecases/restaurant/search_restaurants_usecase.dart';
import 'package:talabatak_customer/domain/usecases/restaurant/watch_restaurants_usecase.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_provider.dart';
import 'package:talabatak_customer/presentation/providers/restaurant_state.dart';

@GenerateMocks([
  GetPopularRestaurantsUseCase,
  GetRestaurantByIdUseCase,
  SearchRestaurantsUseCase,
  WatchRestaurantsUseCase,
])
import 'restaurant_provider_test.mocks.dart';

// ─── Helpers ──────────────────────────────────────────────────────────────

RestaurantEntity _makeRestaurant({
  String id = 'r1',
  String name = 'مطعم Test',
  bool isOpen = true,
  double rating = 4.0,
}) =>
    RestaurantEntity(
      id: id,
      name: name,
      logoUrl: '',
      rating: rating,
      reviewsCount: 5,
      deliveryFee: 10,
      minimumOrder: 30,
      estimatedDeliveryMinutes: 25,
      categoryIds: const ['cat1'],
      isOpen: isOpen,
      latitude: 0,
      longitude: 0,
      address: 'شارع تجريبي',
    );

void main() {
  late MockGetPopularRestaurantsUseCase mockGetPopular;
  late MockGetRestaurantByIdUseCase mockGetById;
  late MockSearchRestaurantsUseCase mockSearch;
  late MockWatchRestaurantsUseCase mockWatch;
  late RestaurantProvider provider;

  // Broadcast stream controller to simulate real-time stream
  late StreamController<Either<Failure, List<RestaurantEntity>>> streamCtrl;

  setUp(() {
    mockGetPopular = MockGetPopularRestaurantsUseCase();
    mockGetById = MockGetRestaurantByIdUseCase();
    mockSearch = MockSearchRestaurantsUseCase();
    mockWatch = MockWatchRestaurantsUseCase();

    streamCtrl =
        StreamController<Either<Failure, List<RestaurantEntity>>>.broadcast();

    // Default: watch returns empty stream
    when(mockWatch.call(any)).thenAnswer((_) => streamCtrl.stream);

    // Default: popular returns empty list
    when(mockGetPopular.call(any)).thenAnswer(
      (_) async => const Right([]),
    );

    provider = RestaurantProvider(
      getPopularRestaurants: mockGetPopular,
      getRestaurantById: mockGetById,
      searchRestaurants: mockSearch,
      watchRestaurants: mockWatch,
    );
  });

  tearDown(() {
    streamCtrl.close();
    provider.dispose();
  });

  // ─── Initial State ────────────────────────────────────────────────────

  test('initial state is RestaurantInitial', () {
    expect(provider.state, isA<RestaurantInitial>());
  });

  // ─── initialize ───────────────────────────────────────────────────────

  test('initialize() transitions to RestaurantLoading then RestaurantLoaded',
      () async {
    final restaurant = _makeRestaurant();

    when(mockGetPopular.call(any)).thenAnswer(
      (_) async => Right([restaurant]),
    );

    await provider.initialize();

    // Emit from stream
    streamCtrl.add(Right([restaurant]));
    await Future<void>.delayed(Duration.zero);

    expect(provider.state, isA<RestaurantLoaded>());
    expect(provider.restaurants, hasLength(1));
    expect(provider.restaurants.first.id, equals('r1'));
  });

  test('initialize() is idempotent — called twice only fetches once', () async {
    await provider.initialize();
    await provider.initialize();

    // Only called once
    verify(mockGetPopular.call(any)).called(1);
  });

  // ─── Search Debounce ─────────────────────────────────────────────────

  test('search() transitions to RestaurantSearching immediately', () async {
    await provider.initialize();
    provider.search('بيتزا');
    expect(provider.state, isA<RestaurantSearching>());
    expect((provider.state as RestaurantSearching).query, equals('بيتزا'));
  });

  test('clearSearch() when query is empty immediately', () async {
    await provider.initialize();
    provider.search('');
    expect(provider.state, isA<RestaurantLoaded>());
  });

  test('search() delivers results after debounce delay', () async {
    final r1 = _makeRestaurant(id: 'r1', name: 'بيتزا هت');
    final r2 = _makeRestaurant(id: 'r2', name: 'بيتزا رانش');

    when(mockSearch.call(any)).thenAnswer(
      (_) async => Right([r1, r2]),
    );

    await provider.initialize();
    provider.search('بيتزا');

    // Wait > 400ms debounce
    await Future<void>.delayed(const Duration(milliseconds: 450));

    expect(provider.state, isA<RestaurantSearchResult>());
    final result = provider.state as RestaurantSearchResult;
    expect(result.results, hasLength(2));
    expect(result.query, equals('بيتزا'));
  });

  test('search() only fires once when called rapidly (debounce)', () async {
    when(mockSearch.call(any)).thenAnswer(
      (_) async => const Right([]),
    );

    await provider.initialize();

    provider.search('ب');
    provider.search('بي');
    provider.search('بيت');
    provider.search('بيتز');
    provider.search('بيتزا');

    await Future<void>.delayed(const Duration(milliseconds: 500));

    // Only the final query should trigger the search use case
    verify(mockSearch.call(any)).called(1);
  });

  // ─── clearSearch ─────────────────────────────────────────────────────

  test('clearSearch() restores RestaurantLoaded state', () async {
    await provider.initialize();

    // Get to search result state
    when(mockSearch.call(any)).thenAnswer(
      (_) async => Right([_makeRestaurant()]),
    );
    provider.search('test');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(provider.state, isA<RestaurantSearchResult>());

    // Clear
    provider.clearSearch();
    expect(provider.state, isA<RestaurantLoaded>());
  });

  // ─── Stream Error ─────────────────────────────────────────────────────

  test('stream error transitions to RestaurantError', () async {
    await provider.initialize();

    streamCtrl.add(Left(FirestoreFailure.unknown()));
    await Future<void>.delayed(Duration.zero);

    expect(provider.state, isA<RestaurantError>());
  });

  // ─── loadRestaurantDetail ─────────────────────────────────────────────

  test('loadRestaurantDetail() transitions through DetailLoading → DetailLoaded',
      () async {
    final r = _makeRestaurant(id: 'r42');
    when(mockGetById.call(any)).thenAnswer((_) async => Right(r));

    await provider.loadRestaurantDetail('r42');

    expect(provider.state, isA<RestaurantDetailLoaded>());
    expect(provider.currentRestaurant?.id, equals('r42'));
  });

  test('loadRestaurantDetail() shows RestaurantError on failure', () async {
    when(mockGetById.call(any)).thenAnswer(
      (_) async => Left(FirestoreFailure.notFound()),
    );

    await provider.loadRestaurantDetail('bad-id');

    expect(provider.state, isA<RestaurantError>());
  });
}
