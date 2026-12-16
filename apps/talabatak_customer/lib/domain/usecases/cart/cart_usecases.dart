import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/use_case.dart';
import '../../entities/cart_entity.dart';
import '../../repositories/cart_repository.dart';

class GetCartUseCase implements UseCase<CartEntity?, NoParams> {
  GetCartUseCase(this.repository);

  final CartRepository repository;

  @override
  Future<Either<Failure, CartEntity?>> call(NoParams params) {
    return repository.getCart();
  }
}

class SaveCartParams {
  const SaveCartParams({required this.cart});
  final CartEntity cart;
}

class SaveCartUseCase implements UseCase<void, SaveCartParams> {
  SaveCartUseCase(this.repository);

  final CartRepository repository;

  @override
  Future<Either<Failure, void>> call(SaveCartParams params) {
    return repository.saveCart(params.cart);
  }
}

class ClearCartUseCase implements UseCase<void, NoParams> {
  ClearCartUseCase(this.repository);

  final CartRepository repository;

  @override
  Future<Either<Failure, void>> call(NoParams params) {
    return repository.clearCart();
  }
}
