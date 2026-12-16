import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/cart_entity.dart';

/// Repository interface for managing the user's shopping cart.
abstract class CartRepository {
  /// Retrieves the persisted cart.
  Future<Either<Failure, CartEntity?>> getCart();

  /// Saves the cart to persistent storage.
  Future<Either<Failure, void>> saveCart(CartEntity cart);

  /// Clears the cart from persistent storage.
  Future<Either<Failure, void>> clearCart();
}
