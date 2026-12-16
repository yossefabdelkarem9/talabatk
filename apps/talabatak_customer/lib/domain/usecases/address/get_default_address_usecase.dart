import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/address_entity.dart';
import '../../repositories/address_repository.dart';

/// Fetch the current default address for a user (one-time).
class GetDefaultAddressUseCase {
  const GetDefaultAddressUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, AddressEntity?>> call(String userId) =>
      _repository.getDefaultAddress(userId);
}
