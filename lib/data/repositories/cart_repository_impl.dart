import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../models/cart_model.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl({required this.prefs});

  final SharedPreferences prefs;

  static const String _tag = 'CartRepositoryImpl';
  static const String _cartKey = 'talabatk_cart_v1';

  @override
  Future<Either<Failure, CartEntity?>> getCart() async {
    try {
      final jsonString = prefs.getString(_cartKey);
      if (jsonString == null) {
        return const Right(null);
      }

      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      final cartModel = CartModel.fromJson(jsonMap);
      return Right(cartModel);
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
