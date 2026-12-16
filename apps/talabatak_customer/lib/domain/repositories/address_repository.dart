import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/address_entity.dart';

/// Abstract contract for address persistence operations.
///
/// Implemented by [AddressRepositoryImpl] in the data layer.
/// All methods return [Either<Failure, T>] for explicit error handling.
/// Real-time updates are provided via [watchAddresses].
///
/// Firestore path convention: users/{userId}/addresses/{addressId}
abstract class AddressRepository {
  // ─── Create ──────────────────────────────────────────────────────────

  /// Persist a new address for the user.
  ///
  /// If [address.isDefault] is true, all other addresses for the
  /// user are atomically cleared of their default flag.
  /// Returns the saved [AddressEntity] with server-set timestamps.
  Future<Either<Failure, AddressEntity>> addAddress(AddressEntity address);

  // ─── Update ──────────────────────────────────────────────────────────

  /// Update an existing address document.
  ///
  /// If [address.isDefault] is true, clears isDefault on all other
  /// addresses atomically before setting the new default.
  /// Returns the fully updated [AddressEntity].
  Future<Either<Failure, AddressEntity>> updateAddress(AddressEntity address);

  // ─── Delete ──────────────────────────────────────────────────────────

  /// Permanently delete an address document.
  ///
  /// If the deleted address was the default, the caller is responsible
  /// for setting a new default (e.g., the next available address).
  Future<Either<Failure, void>> deleteAddress({
    required String userId,
    required String addressId,
  });

  // ─── Read (One-time) ─────────────────────────────────────────────────

  /// Fetch all saved addresses for [userId], ordered by [createdAt] ascending.
  Future<Either<Failure, List<AddressEntity>>> getAddresses(String userId);

  /// Fetch the currently active default address for [userId].
  /// Returns [Right(null)] if no default is set.
  Future<Either<Failure, AddressEntity?>> getDefaultAddress(String userId);

  // ─── Read (Real-time) ────────────────────────────────────────────────

  /// Real-time stream of all addresses for [userId].
  ///
  /// Emits [Right(list)] on every Firestore snapshot update.
  /// Emits [Left(failure)] on stream errors.
  /// Never completes — cancel the subscription to stop listening.
  Stream<Either<Failure, List<AddressEntity>>> watchAddresses(String userId);

  // ─── Default Management ──────────────────────────────────────────────

  /// Atomically set [addressId] as the default for [userId].
  ///
  /// Uses a Firestore batch write to:
  ///   1. Clear [isDefault] on all existing addresses.
  ///   2. Set [isDefault = true] on [addressId].
  Future<Either<Failure, void>> setDefaultAddress({
    required String userId,
    required String addressId,
  });
}
