import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../data/models/address_model.dart';
import '../../data/services/firestore_service.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/repositories/address_repository.dart';

/// Firestore-backed implementation of [AddressRepository].
///
/// All addresses are stored in the sub-collection:
///   users/{userId}/addresses/{addressId}
///
/// Using [FirestoreService.setSubDocument], [streamSubCollection],
/// [deleteSubDocument], and [runBatch] for atomic default management.
class AddressRepositoryImpl implements AddressRepository {
  AddressRepositoryImpl({required FirestoreService firestoreService})
      : _db = firestoreService;

  final FirestoreService _db;
  static const String _tag = 'AddressRepositoryImpl';

  // ─── Collection Path Helpers ──────────────────────────────────────

  static const String _users = AppConstants.usersCollection;
  static const String _addresses = AppConstants.userAddressesSubCollection;

  // ─── Create ──────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, AddressEntity>> addAddress(
      AddressEntity address) async {
    AppLogger.info(
        'addAddress: userId=${address.userId} label=${address.label}',
        tag: _tag);
    try {
      // Generate a new document ID
      final docId = _db.generateId(
          '$_users/${address.userId}/$_addresses');
      final withId = address.copyWith(id: docId);
      final model = AddressModel.fromEntity(withId);

      // If this is the new default, clear existing defaults first
      if (model.isDefault) {
        final clearResult = await _clearDefaultsExcept(
          userId: model.userId,
          exceptId: docId,
        );
        if (clearResult.isLeft()) return clearResult.map((_) => model);
      }

      final result = await _db.setSubDocument(
        parentCollection: _users,
        parentId: model.userId,
        subCollection: _addresses,
        docId: docId,
        data: model.toFirestore(isNew: true),
        merge: false,
      );

      return await result.fold(
        (failure) => Left(failure),
        (_) => Right(model),
      );
    } on FirebaseException catch (e, stack) {
      AppLogger.error('addAddress failed', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e));
    } catch (e, stack) {
      AppLogger.error('addAddress unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Update ──────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, AddressEntity>> updateAddress(
      AddressEntity address) async {
    AppLogger.info(
        'updateAddress: id=${address.id} userId=${address.userId}',
        tag: _tag);
    try {
      final model = AddressModel.fromEntity(address);

      if (model.isDefault) {
        final clearResult = await _clearDefaultsExcept(
          userId: model.userId,
          exceptId: model.id,
        );
        if (clearResult.isLeft()) return clearResult.map((_) => model);
      }

      final result = await _db.setSubDocument(
        parentCollection: _users,
        parentId: model.userId,
        subCollection: _addresses,
        docId: model.id,
        data: model.toFirestore(),
        merge: true,
      );

      return await result.fold(
        (failure) => Left(failure),
        (_) => Right(model),
      );
    } on FirebaseException catch (e, stack) {
      AppLogger.error('updateAddress failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e));
    } catch (e, stack) {
      AppLogger.error('updateAddress unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Delete ──────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    AppLogger.info('deleteAddress: userId=$userId addressId=$addressId',
        tag: _tag);
    final result = await _db.deleteSubDocument(
      parentCollection: _users,
      parentId: userId,
      subCollection: _addresses,
      docId: addressId,
    );
    return result.fold(Left.new, (_) => const Right(null));
  }

  // ─── Read (One-time) ─────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses(
      String userId) async {
    AppLogger.debug('getAddresses: userId=$userId', tag: _tag);
    try {
      final collection = _db.instance
          .collection(_users)
          .doc(userId)
          .collection(_addresses)
          .orderBy('createdAt', descending: false);

      final snapshot = await collection.get();
      final List<AddressEntity> addresses = snapshot.docs
          .map<AddressEntity>((doc) => AddressModel.fromFirestore(doc.data(), doc.id))
          .toList();

      return Right(addresses);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('getAddresses failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e));
    } catch (e, stack) {
      AppLogger.error('getAddresses unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  @override
  Future<Either<Failure, AddressEntity?>> getDefaultAddress(
      String userId) async {
    AppLogger.debug('getDefaultAddress: userId=$userId', tag: _tag);
    try {
      final snapshot = await _db.instance
          .collection(_users)
          .doc(userId)
          .collection(_addresses)
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return const Right(null);

      final doc = snapshot.docs.first;
      return Right(AddressModel.fromFirestore(doc.data(), doc.id));
    } on FirebaseException catch (e, stack) {
      AppLogger.error('getDefaultAddress failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e));
    } catch (e, stack) {
      AppLogger.error('getDefaultAddress unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Read (Real-time) ────────────────────────────────────────────────

  @override
  Stream<Either<Failure, List<AddressEntity>>> watchAddresses(
      String userId) {
    AppLogger.debug('watchAddresses: userId=$userId', tag: _tag);
    return _db
        .instance
        .collection(_users)
        .doc(userId)
        .collection(_addresses)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map<Either<Failure, List<AddressEntity>>>((snapshot) {
          final List<AddressEntity> addresses = snapshot.docs
              .map<AddressEntity>((doc) => AddressModel.fromFirestore(doc.data(), doc.id))
              .toList();
          return Right(addresses);
        })
        .handleError((Object error, StackTrace stack) {
          AppLogger.error('watchAddresses stream error',
              tag: _tag, error: error, stackTrace: stack);
          if (error is FirebaseException) {
            return Left(ErrorHandler.handleFirebaseException(error));
          }
          return Left(FirestoreFailure.unknown());
        });
  }

  // ─── Default Management ──────────────────────────────────────────────

  @override
  Future<Either<Failure, void>> setDefaultAddress({
    required String userId,
    required String addressId,
  }) async {
    AppLogger.info(
        'setDefaultAddress: userId=$userId addressId=$addressId',
        tag: _tag);
    try {
      // Fetch all addresses to build the batch
      final snapshot = await _db.instance
          .collection(_users)
          .doc(userId)
          .collection(_addresses)
          .get();

      if (snapshot.docs.isEmpty) {
        return Left(FirestoreFailure(
          message: 'لا توجد عناوين محفوظة',
          code: 'no-addresses',
        ));
      }

      // Batch: clear all defaults, then set the new one
      final batchResult = await _db.runBatch((batch) {
        for (final doc in snapshot.docs) {
          final ref = _db.instance
              .collection(_users)
              .doc(userId)
              .collection(_addresses)
              .doc(doc.id);
          batch.update(ref, {'isDefault': doc.id == addressId});
        }
      });

      return await batchResult.fold(Left.new, (_) => const Right(null));
    } on FirebaseException catch (e, stack) {
      AppLogger.error('setDefaultAddress failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e));
    } catch (e, stack) {
      AppLogger.error('setDefaultAddress unexpected error',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Private Helpers ─────────────────────────────────────────────────

  /// Batch-clear [isDefault] on all addresses except [exceptId].
  Future<Either<Failure, void>> _clearDefaultsExcept({
    required String userId,
    required String exceptId,
  }) async {
    try {
      final snapshot = await _db.instance
          .collection(_users)
          .doc(userId)
          .collection(_addresses)
          .where('isDefault', isEqualTo: true)
          .get();

      // Filter docs that are not the new default
      final toUpdate =
          snapshot.docs.where((doc) => doc.id != exceptId).toList();

      if (toUpdate.isEmpty) return const Right(null);

      return await _db.runBatch((batch) {
        for (final doc in toUpdate) {
          final ref = _db.instance
              .collection(_users)
              .doc(userId)
              .collection(_addresses)
              .doc(doc.id);
          batch.update(ref, {'isDefault': false});
        }
      });
    } catch (_) {
      return const Right(null); // Non-blocking: best-effort clear
    }
  }
}
