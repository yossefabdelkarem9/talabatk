import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/restaurant_entity.dart';
import '../../data/models/category_model.dart';
import '../../data/models/restaurant_model.dart';
import '../logger/app_logger.dart';

/// SharedPreferences-based local cache for Module 8 data.
///
/// ─── Cache Strategy ─────────────────────────────────────────────────────
/// • Categories: TTL 30 minutes — changes infrequently
/// • Popular Restaurants: TTL 10 minutes — changes more often
///
/// On initialize: serve cached data immediately, refresh from Firestore
/// in the background. This gives instant perceived performance.
///
/// ─── Why SharedPreferences and not Hive? ────────────────────────────────
/// SharedPreferences is already in pubspec.yaml. Adding Hive would require
/// codegen (build_runner) and a new dependency. For the data volumes in this
/// module (< 50 categories, < 20 popular restaurants) SharedPreferences +
/// jsonEncode/jsonDecode is sufficient and adds zero overhead.
class LocalCacheService {
  LocalCacheService(this._prefs);

  final SharedPreferences _prefs;

  static const String _tag = 'LocalCacheService';

  // ─── TTL Constants ────────────────────────────────────────────────────

  static const Duration _categoriesTtl = Duration(minutes: 30);
  static const Duration _popularRestaurantsTtl = Duration(minutes: 10);

  // ─── Keys ─────────────────────────────────────────────────────────────

  static const String _categoriesKey = 'cache_categories_v1';
  static const String _categoriesTsKey = 'cache_categories_ts_v1';
  static const String _popularKey = 'cache_popular_restaurants_v1';
  static const String _popularTsKey = 'cache_popular_restaurants_ts_v1';

  // ─── Categories ───────────────────────────────────────────────────────

  /// Persist categories to SharedPreferences as JSON.
  Future<void> saveCategories(List<CategoryEntity> categories) async {
    try {
      final list = categories
          .map((c) => CategoryModel.fromEntity(c).toMap())
          .toList();
      await _prefs.setString(_categoriesKey, jsonEncode(list));
      await _prefs.setInt(
        _categoriesTsKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      AppLogger.debug(
        'Cached ${categories.length} categories',
        tag: _tag,
      );
    } catch (e) {
      AppLogger.warning('Failed to cache categories', tag: _tag, extra: e);
    }
  }

  /// Load cached categories.
  ///
  /// Returns null when:
  /// - No cache exists
  /// - Cache is older than [_categoriesTtl]
  /// - Cache is corrupted
  List<CategoryEntity>? loadCategories() {
    try {
      if (!_isFresh(_categoriesTsKey, _categoriesTtl)) return null;
      final raw = _prefs.getString(_categoriesKey);
      if (raw == null) return null;

      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(CategoryModel.fromMap)
          .toList();
      AppLogger.debug('Cache hit: ${list.length} categories', tag: _tag);
      return list;
    } catch (e) {
      AppLogger.warning('Category cache corrupted', tag: _tag, extra: e);
      return null;
    }
  }

  // ─── Popular Restaurants ──────────────────────────────────────────────

  /// Persist popular restaurants to SharedPreferences as JSON.
  Future<void> savePopularRestaurants(
    List<RestaurantEntity> restaurants,
  ) async {
    try {
      final list = restaurants
          .map((r) => RestaurantModel.fromEntity(r).toMap())
          .toList();
      await _prefs.setString(_popularKey, jsonEncode(list));
      await _prefs.setInt(
        _popularTsKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      AppLogger.debug(
        'Cached ${restaurants.length} popular restaurants',
        tag: _tag,
      );
    } catch (e) {
      AppLogger.warning(
        'Failed to cache popular restaurants',
        tag: _tag,
        extra: e,
      );
    }
  }

  /// Load cached popular restaurants.
  ///
  /// Returns null when cache is missing, stale, or corrupted.
  List<RestaurantEntity>? loadPopularRestaurants() {
    try {
      if (!_isFresh(_popularTsKey, _popularRestaurantsTtl)) return null;
      final raw = _prefs.getString(_popularKey);
      if (raw == null) return null;

      final list = (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(RestaurantModel.fromMap)
          .toList();
      AppLogger.debug(
        'Cache hit: ${list.length} popular restaurants',
        tag: _tag,
      );
      return list;
    } catch (e) {
      AppLogger.warning(
        'Popular restaurants cache corrupted',
        tag: _tag,
        extra: e,
      );
      return null;
    }
  }

  // ─── Cache Invalidation ───────────────────────────────────────────────

  /// Clear all Module 8 cache entries.
  Future<void> clearAll() async {
    await _prefs.remove(_categoriesKey);
    await _prefs.remove(_categoriesTsKey);
    await _prefs.remove(_popularKey);
    await _prefs.remove(_popularTsKey);
    AppLogger.debug('Module 8 cache cleared', tag: _tag);
  }

  // ─── Private Helpers ──────────────────────────────────────────────────

  bool _isFresh(String timestampKey, Duration ttl) {
    final ts = _prefs.getInt(timestampKey);
    if (ts == null) return false;
    final age = DateTime.now().millisecondsSinceEpoch - ts;
    return age < ttl.inMilliseconds;
  }
}
