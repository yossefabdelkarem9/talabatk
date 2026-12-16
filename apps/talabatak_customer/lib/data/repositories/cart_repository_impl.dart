import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../models/cart_item_model.dart';
import '../models/cart_model.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required this.prefs});

  final SharedPreferences prefs;

  static const String _tag = 'CartRepositoryImpl';
  static const String _cartKey = 'talabatk_cart_v2';
  static const String _legacyCartKey = 'talabatk_cart_v1';

  @override
  Future<Either<Failure, CartEntity?>> getCart() async {
    try {
      // 1. Try to read V2 cart
      final jsonStringV2 = prefs.getString(_cartKey);
      if (jsonStringV2 != null) {
        final jsonMap = jsonDecode(jsonStringV2) as Map<String, dynamic>;
        return Right(CartModel.fromJson(jsonMap));
      }

      // 2. Fallback to V1 cart migration
      final jsonStringV1 = prefs.getString(_legacyCartKey);
      if (jsonStringV1 != null) {
        final legacyMap = jsonDecode(jsonStringV1) as Map<String, dynamic>;
        
        // Transform V1 schema to V2 schema
        final items = (legacyMap['items'] as List<dynamic>?) ?? [];
        final transformedItems = items.map((i) {
          final itemMap = i as Map<String, dynamic>;
          itemMap['merchantId'] = itemMap['restaurantId']; // Map old key
          return itemMap;
        }).toList();

        final migratedCart = CartModel(
          merchantGroups: [
            MerchantCartGroupModel(
              merchantId: legacyMap['restaurantId'] as String? ?? 'unknown',
              merchantName: legacyMap['restaurantName'] as String? ?? 'Unknown',
              merchantImage: legacyMap['restaurantImage'] as String?,
              items: transformedItems.map((i) => CartItemModel.fromJson(i)).toList(),
              deliveryFee: (legacyMap['deliveryFee'] as num?)?.toDouble() ?? 0.0,
              taxes: (legacyMap['taxes'] as num?)?.toDouble() ?? 0.0,
            )
          ]
        );

        // Save new V2 cart and delete legacy V1 cart
        final jsonString = jsonEncode(migratedCart.toJson());
        await prefs.setString(_cartKey, jsonString);
        await prefs.remove(_legacyCartKey);

        return Right(migratedCart);
      }

      return const Right(null);
    } catch (e, stack) {
      AppLogger.error('Failed to get cart',
          tag: _tag, error: e, stackTrace: stack);
      return Left(CacheFailure.readError());
    }
  }

  @override
  Future<Either<Failure, void>> saveCart(CartEntity cart) async {
    try {
      final cartModel = CartModel.fromEntity(cart);
      final jsonString = jsonEncode(cartModel.toJson());
      await prefs.setString(_cartKey, jsonString);
      return const Right(null);
    } catch (e, stack) {
      AppLogger.error('Failed to save cart',
          tag: _tag, error: e, stackTrace: stack);
      return Left(CacheFailure.writeError());
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await prefs.remove(_cartKey);
      return const Right(null);
    } catch (e, stack) {
      AppLogger.error('Failed to clear cart',
          tag: _tag, error: e, stackTrace: stack);
      return Left(CacheFailure.writeError());
    }
  }
}
