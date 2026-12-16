import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../repositories/address_repository.dart';

class SetDefaultAddressParams {
  const SetDefaultAddressParams({
    required this.userId,
    required this.addressId,
  });
  final String userId;
  final String addressId;
}

/// Atomically set an address as the user's default.
///
/// Uses a Firestore batch write to clear all other defaults
/// and mark only [addressId] as [isDefault = true].
class SetDefaultAddressUseCase {
  const SetDefaultAddressUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, void>> call(SetDefaultAddressParams params) =>
      _repository.setDefaultAddress(
        userId: params.userId,
        addressId: params.addressId,
      );
}
