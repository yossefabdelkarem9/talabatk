import 'package:dartz/dartz.dart';
import '../../../core/errors/failures.dart';
import '../../entities/address_entity.dart';
import '../../repositories/address_repository.dart';

/// Real-time stream of all addresses for a user.
///
/// Returns a [Stream] that emits every time the user's
/// address sub-collection changes in Firestore.
class WatchAddressesUseCase {
  const WatchAddressesUseCase(this._repository);
  final AddressRepository _repository;

  Stream<Either<Failure, List<AddressEntity>>> call(String userId) =>
      _repository.watchAddresses(userId);
}
