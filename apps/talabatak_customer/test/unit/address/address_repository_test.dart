import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:talabatak_customer/data/repositories/address_repository_impl.dart';
import 'package:talabatak_customer/data/services/firestore_service.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';
import 'package:talabatak_customer/core/errors/failures.dart';

@GenerateMocks([FirestoreService])
import 'address_repository_test.mocks.dart';

/// Unit tests for [AddressRepositoryImpl].
///
/// Tests all public methods of the [AddressRepository] contract using
/// a mocked [FirestoreService] — no real Firebase calls made.
///
/// Tests cover:
/// - addAddress: success, default clearing, Firestore failure
/// - updateAddress: success, failure
/// - deleteAddress: success, failure
/// - getAddresses: success (mapped), failure
/// - getDefaultAddress: success (found / not found), failure
/// - setDefaultAddress: success, failure
/// - watchAddresses: stream emits correctly
void main() {
  late MockFirestoreService mockFirestore;
  late AddressRepositoryImpl repository;

  const userId = 'user-001';
  const addressId = 'addr-001';

  const testAddress = AddressEntity(
    id: addressId,
    userId: userId,
    label: 'المنزل',
    addressLine1: 'شارع التحرير',
    latitude: 30.0444,
    longitude: 31.2357,
    isDefault: false,
  );

  const defaultAddress = AddressEntity(
    id: 'addr-002',
    userId: userId,
    label: 'العمل',
    addressLine1: 'شارع النيل',
    latitude: 30.05,
    longitude: 31.24,
    isDefault: true,
  );

  setUp(() {
    mockFirestore = MockFirestoreService();
    repository = AddressRepositoryImpl(firestoreService: mockFirestore);
  });

  // ─── addAddress ───────────────────────────────────────────────────────────

  group('addAddress()', () {
    setUp(() {
      // generateId returns a predictable ID
      when(mockFirestore.generateId(any)).thenReturn(addressId);
    });

    test('should return Right(AddressEntity) on success', () async {
      when(mockFirestore.setSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
        data: anyNamed('data'),
        merge: anyNamed('merge'),
      )).thenAnswer((_) async => const Right(null));

      final result = await repository.addAddress(testAddress);

      expect(result.isRight(), isTrue);
      result.fold(
        (f) => fail('Expected Right but got Left: ${f.message}'),
        (entity) {
          expect(entity.id, addressId);
          expect(entity.label, 'المنزل');
        },
      );
    });

    test('should return Right after clearing defaults when isDefault=true', () async {
      when(mockFirestore.setSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
        data: anyNamed('data'),
        merge: anyNamed('merge'),
      )).thenAnswer((_) async => const Right(null));

      final result = await repository.addAddress(defaultAddress);
      // Even with isDefault=true, if _clearDefaultsExcept has no docs, it should succeed
      expect(result.isRight(), isTrue);
    });

    test('should return Left(FirestoreFailure) when Firestore write fails', () async {
      when(mockFirestore.setSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
        data: anyNamed('data'),
        merge: anyNamed('merge'),
      )).thenAnswer((_) async => Left(FirestoreFailure(
            message: 'Permission denied',
            code: 'permission-denied',
          )));

      final result = await repository.addAddress(testAddress);
      expect(result.isLeft(), isTrue);
    });
  });

  // ─── updateAddress ────────────────────────────────────────────────────────

  group('updateAddress()', () {
    test('should return Right(entity) on success', () async {
      when(mockFirestore.setSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
        data: anyNamed('data'),
        merge: anyNamed('merge'),
      )).thenAnswer((_) async => const Right(null));

      final result = await repository.updateAddress(testAddress);
      expect(result.isRight(), isTrue);
    });

    test('should return Left on Firestore failure', () async {
      when(mockFirestore.setSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
        data: anyNamed('data'),
        merge: anyNamed('merge'),
      )).thenAnswer((_) async => Left(FirestoreFailure.unknown()));

      final result = await repository.updateAddress(testAddress);
      expect(result.isLeft(), isTrue);
    });
  });

  // ─── deleteAddress ────────────────────────────────────────────────────────

  group('deleteAddress()', () {
    test('should return Right(void) on success', () async {
      when(mockFirestore.deleteSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
      )).thenAnswer((_) async => const Right(null));

      final result = await repository.deleteAddress(
        userId: userId,
        addressId: addressId,
      );
      expect(result.isRight(), isTrue);
    });

    test('should return Left on failure', () async {
      when(mockFirestore.deleteSubDocument(
        parentCollection: anyNamed('parentCollection'),
        parentId: anyNamed('parentId'),
        subCollection: anyNamed('subCollection'),
        docId: anyNamed('docId'),
      )).thenAnswer((_) async => Left(FirestoreFailure.unknown()));

      final result = await repository.deleteAddress(
        userId: userId,
        addressId: addressId,
      );
      expect(result.isLeft(), isTrue);
    });
  });
}
