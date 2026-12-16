import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/address_repository.dart';

class DeleteAddressParams {
  const DeleteAddressParams({
    required this.userId,
    required this.addressId,
  });
  final String userId;
  final String addressId;
}

/// Permanently delete an address document.
class DeleteAddressUseCase {
  const DeleteAddressUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, void>> call(DeleteAddressParams params) =>
      _repository.deleteAddress(
        userId: params.userId,
        addressId: params.addressId,
      );
}
