import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/address_entity.dart';
import '../../repositories/address_repository.dart';

/// One-time fetch of all addresses for a user.
class GetAddressesUseCase {
  const GetAddressesUseCase(this._repository);
  final AddressRepository _repository;

  Future<Either<Failure, List<AddressEntity>>> call(String userId) =>
      _repository.getAddresses(userId);
}
