import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/domain/entities/category_entity.dart';
import 'package:talabatak_customer/domain/usecases/category/get_categories_usecase.dart';
import 'package:talabatak_customer/domain/usecases/category/watch_categories_usecase.dart';
import 'package:talabatak_customer/presentation/providers/category_provider.dart';
import 'package:talabatak_customer/presentation/providers/category_state.dart';

@GenerateMocks([GetCategoriesUseCase, WatchCategoriesUseCase])
import 'category_provider_test.mocks.dart';

// ─── Helper ───────────────────────────────────────────────────────────────

CategoryEntity _makeCategory({
  String id = 'cat1',
  String name = 'بيتزا',
  int sortOrder = 0,
}) =>
    CategoryEntity(
      id: id,
      name: name,
      icon: '🍕',
      sortOrder: sortOrder,
      isActive: true,
    );

void main() {
  late MockGetCategoriesUseCase mockGetCategories;
  late MockWatchCategoriesUseCase mockWatch;
  late CategoryProvider provider;
  late StreamController<Either<Failure, List<CategoryEntity>>> streamCtrl;

  setUp(() {
    mockGetCategories = MockGetCategoriesUseCase();
    mockWatch = MockWatchCategoriesUseCase();
    streamCtrl =
        StreamController<Either<Failure, List<CategoryEntity>>>.broadcast();

    when(mockWatch.call()).thenAnswer((_) => streamCtrl.stream);
    when(mockGetCategories.call()).thenAnswer(
      (_) async => const Right([]),
    );

    provider = CategoryProvider(
      getCategories: mockGetCategories,
      watchCategories: mockWatch,
    );
  });

  tearDown(() {
    streamCtrl.close();
    provider.dispose();
  });

  // ─── Initial State ────────────────────────────────────────────────────

  test('initial state is CategoryInitial', () {
    expect(provider.state, isA<CategoryInitial>());
  });

  test('categories returns [] in initial state', () {
    expect(provider.categories, isEmpty);
  });

  // ─── initialize ───────────────────────────────────────────────────────

  test('initialize() transitions to CategoryLoading', () async {
    // Don't await — check intermediate state
    provider.initialize();
    expect(provider.state, isA<CategoryLoading>());
  });

  test('initialize() transitions to CategoryLoaded when stream emits', () async {
    final cat = _makeCategory();

    await provider.initialize();
    streamCtrl.add(Right([cat]));
    await Future<void>.delayed(Duration.zero);

    expect(provider.state, isA<CategoryLoaded>());
    expect(provider.categories, hasLength(1));
    expect(provider.categories.first.id, equals('cat1'));
  });

  test('initialize() serves cache when getCategories returns data', () async {
    final cat = _makeCategory(id: 'cached');
    when(mockGetCategories.call()).thenAnswer(
      (_) async => Right([cat]),
    );

    await provider.initialize();
    await Future<void>.delayed(Duration.zero);

    // State should be loaded from cache
    expect(provider.categories, isNotEmpty);
    expect(provider.categories.first.id, equals('cached'));
  });

  test('initialize() is idempotent — called twice only fetches once', () async {
    await provider.initialize();
    await provider.initialize();

    verify(mockGetCategories.call()).called(1);
    verify(mockWatch.call()).called(1);
  });

  // ─── Stream Updates ───────────────────────────────────────────────────

  test('stream update replaces category list', () async {
    final cat1 = _makeCategory(id: 'cat1', name: 'بيتزا');
    final cat2 = _makeCategory(id: 'cat2', name: 'برغر');

    await provider.initialize();

    streamCtrl.add(Right([cat1]));
    await Future<void>.delayed(Duration.zero);
    expect(provider.categories, hasLength(1));

    streamCtrl.add(Right([cat1, cat2]));
    await Future<void>.delayed(Duration.zero);
    expect(provider.categories, hasLength(2));
  });

  // ─── Error Handling ───────────────────────────────────────────────────

  test('stream failure emits CategoryError', () async {
    await provider.initialize();

    streamCtrl.add(Left(FirestoreFailure.unknown()));
    await Future<void>.delayed(Duration.zero);

    expect(provider.state, isA<CategoryError>());
    final errorState = provider.state as CategoryError;
    expect(errorState.message, isNotEmpty);
  });

  test('stream failure preserves previous categories', () async {
    final cat = _makeCategory();
    await provider.initialize();

    streamCtrl.add(Right([cat]));
    await Future<void>.delayed(Duration.zero);
    expect(provider.categories, hasLength(1));

    streamCtrl.add(Left(FirestoreFailure.permissionDenied()));
    await Future<void>.delayed(Duration.zero);

    expect(provider.state, isA<CategoryError>());
    final errorState = provider.state as CategoryError;
    expect(errorState.previousCategories, hasLength(1));
  });

  // ─── retry ────────────────────────────────────────────────────────────

  test('retry() re-runs initialization after error', () async {
    await provider.initialize();

    streamCtrl.add(Left(FirestoreFailure.unknown()));
    await Future<void>.delayed(Duration.zero);
    expect(provider.state, isA<CategoryError>());

    provider.retry();
    expect(provider.state, isA<CategoryLoading>());
    // verify that initialize ran again
    verify(mockGetCategories.call()).called(greaterThanOrEqualTo(1));
  });

  // ─── Cache Hit Scenario ───────────────────────────────────────────────

  test('categories returns previousCategories when in error state with data',
      () async {
    final cat = _makeCategory();
    await provider.initialize();

    streamCtrl.add(Right([cat]));
    await Future<void>.delayed(Duration.zero);

    streamCtrl.add(Left(FirestoreFailure.unknown()));
    await Future<void>.delayed(Duration.zero);

    // Even in error state, categories getter returns previous data
    expect(provider.categories, hasLength(1));
    expect(provider.categories.first.id, equals('cat1'));
  });
}
