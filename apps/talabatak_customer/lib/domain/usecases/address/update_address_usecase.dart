import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/address_entity.dart';
import '../../repositories/address_repository.dart';

class UpdateAddressParams {
  const UpdateAddressParams({required this.address});
  final AddressEntity address;
}

/// Update an existing address document.
class UpdateAddressUseCase {
  const UpdateAddressUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, AddressEntity>> call(UpdateAddressParams params) =>
      _repository.updateAddress(params.address);
}
