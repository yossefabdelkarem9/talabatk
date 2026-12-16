import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/category/get_categories_usecase.dart';
import '../../domain/usecases/category/watch_categories_usecase.dart';
import 'category_state.dart';

/// State management for the categories module.
///
/// ─── State Machine ──────────────────────────────────────────────────────
/// CategoryInitial
///   ↓ initialize()
/// CategoryLoading
///   ↓ stream emits (or cache hit)
/// CategoryLoaded ← real-time updates
///   ↓ error
/// CategoryError (optional previous list)
///
/// ─── Caching ────────────────────────────────────────────────────────────
/// [GetCategoriesUseCase] uses [LocalCacheService] internally.
/// Categories are re-fetched from Firestore only when cache is stale
/// (> 30 min). On app restart, cached data is served instantly.
class CategoryProvider extends ChangeNotifier {
  CategoryProvider({
    required GetCategoriesUseCase getCategories,
    required WatchCategoriesUseCase watchCategories,
  })  : _getCategories = getCategories,
        _watchCategories = watchCategories;

  final GetCategoriesUseCase _getCategories;
  final WatchCategoriesUseCase _watchCategories;

  static const String _tag = 'CategoryProvider';

  CategoryState _state = const CategoryInitial();
  CategoryState get state => _state;

  StreamSubscription<dynamic>? _subscription;
  bool _initialized = false;

  // ─── Convenience Getters ─────────────────────────────────────────────

  bool get isLoading => _state is CategoryLoading;

  List<CategoryEntity> get categories => switch (_state) {
        CategoryLoaded s => s.categories,
        CategoryError s => s.previousCategories ?? [],
        _ => [],
      };

  // ─── Lifecycle ───────────────────────────────────────────────────────

  /// Initialize: serve cache instantly, then subscribe to real-time stream.
  ///
  /// Safe to call multiple times — only runs once.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    AppLogger.debug('initialize()', tag: _tag);
    _setState(const CategoryLoading());

    // 1. Serve cached data immediately (if available)
    final cached = await _getCategories.call();
    cached.fold(
      (failure) {
        AppLogger.warning('Cache/initial fetch failed', tag: _tag);
        // Don't setState error yet — stream may recover
      },
      (list) {
        if (list.isNotEmpty) {
          _setState(CategoryLoaded(categories: list));
        }
      },
    );

    // 2. Subscribe to real-time stream
    _subscription?.cancel();
    _subscription = _watchCategories.call().listen(
      (result) {
        result.fold(
          (failure) {
            AppLogger.error('watchCategories failure', tag: _tag);
            _setState(CategoryError(
              failure: failure,
              previousCategories: categories.isEmpty ? null : categories,
            ));
          },
          (list) => _setState(CategoryLoaded(categories: list)),
        );
      },
      onError: (Object error) {
        AppLogger.error('watchCategories stream error', tag: _tag, error: error);
        _setState(CategoryError(
          failure: FirestoreFailure.unknown(),
          previousCategories: categories.isEmpty ? null : categories,
        ));
      },
    );
  }

  /// Retry after error — resets initialization flag.
  void retry() {
    _initialized = false;
    initialize();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _subscription = null;
    _initialized = false;
    super.dispose();
  }

  // ─── Private ─────────────────────────────────────────────────────────

  void _setState(CategoryState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
