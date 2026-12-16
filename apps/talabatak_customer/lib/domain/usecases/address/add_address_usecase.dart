import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/address_entity.dart';
import '../../repositories/address_repository.dart';

class AddAddressParams {
  const AddAddressParams({required this.address});
  final AddressEntity address;
}

/// Add a new address for the authenticated user.
class AddAddressUseCase {
  const AddAddressUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, AddressEntity>> call(AddAddressParams params) =>
      _repository.addAddress(params.address);
}
