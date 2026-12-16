import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:talabatak_customer/domain/entities/address_entity.dart';
import 'package:talabatak_customer/domain/usecases/address/add_address_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/delete_address_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/get_addresses_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/get_default_address_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/set_default_address_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/update_address_usecase.dart';
import 'package:talabatak_customer/domain/usecases/address/watch_addresses_usecase.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/presentation/providers/address_provider.dart';
import 'package:talabatak_customer/presentation/providers/address_state.dart';

@GenerateMocks([
  AddAddressUseCase,
  UpdateAddressUseCase,
  DeleteAddressUseCase,
  SetDefaultAddressUseCase,
  WatchAddressesUseCase,
  GetAddressesUseCase,
  GetDefaultAddressUseCase,
])
import 'address_provider_test.mocks.dart';

/// Unit tests for [AddressProvider].
///
/// Tests cover:
/// - Initial state
/// - State transitions during stream subscription
/// - CRUD operations: addAddress, updateAddress, deleteAddress, setDefaultAddress
/// - Error handling and clearError
/// - Convenience getters: addresses, defaultAddress, isLoading
void main() {
  // ─── Fixtures ────────────────────────────────────────────────────────────

  const testAddress = AddressEntity(
    id: 'addr-001',
    userId: 'user-001',
    label: 'المنزل',
    addressLine1: 'شارع التحرير',
    latitude: 30.0444,
    longitude: 31.2357,
    isDefault: true,
  );

  const testAddress2 = AddressEntity(
    id: 'addr-002',
    userId: 'user-001',
    label: 'العمل',
    addressLine1: 'شارع النيل',
    latitude: 30.05,
    longitude: 31.24,
    isDefault: false,
  );

  late MockAddAddressUseCase mockAddAddress;
  late MockUpdateAddressUseCase mockUpdateAddress;
  late MockDeleteAddressUseCase mockDeleteAddress;
  late MockSetDefaultAddressUseCase mockSetDefault;
  late MockWatchAddressesUseCase mockWatchAddresses;
  late MockGetAddressesUseCase mockGetAddresses;
  late MockGetDefaultAddressUseCase mockGetDefaultAddress;
  late AddressProvider provider;
  late StreamController<Either<Failure, List<AddressEntity>>> streamCtrl;

  setUp(() {
    mockAddAddress = MockAddAddressUseCase();
    mockUpdateAddress = MockUpdateAddressUseCase();
    mockDeleteAddress = MockDeleteAddressUseCase();
    mockSetDefault = MockSetDefaultAddressUseCase();
    mockWatchAddresses = MockWatchAddressesUseCase();
    mockGetAddresses = MockGetAddressesUseCase();
    mockGetDefaultAddress = MockGetDefaultAddressUseCase();

    streamCtrl = StreamController<Either<Failure, List<AddressEntity>>>();
    when(mockWatchAddresses.call(any)).thenAnswer((_) => streamCtrl.stream);

    provider = AddressProvider(
      addAddress: mockAddAddress,
      updateAddress: mockUpdateAddress,
      deleteAddress: mockDeleteAddress,
      setDefaultAddress: mockSetDefault,
      watchAddresses: mockWatchAddresses,
      getAddresses: mockGetAddresses,
      getDefaultAddress: mockGetDefaultAddress,
    );
  });

  tearDown(() {
    streamCtrl.close();
    provider.dispose();
  });

  // ─── Initial State ────────────────────────────────────────────────────────

  group('Initial state', () {
    test('should start in AddressInitial', () {
      expect(provider.state, isA<AddressInitial>());
    });

    test('addresses getter should return empty list initially', () {
      expect(provider.addresses, isEmpty);
    });

    test('defaultAddress getter should return null initially', () {
      expect(provider.defaultAddress, isNull);
    });

    test('isLoading should be false initially', () {
      expect(provider.isLoading, isFalse);
    });
  });

  // ─── initialize() ─────────────────────────────────────────────────────────

  group('initialize()', () {
    test('should transition to AddressLoading', () {
      provider.initialize('user-001');
      expect(provider.state, isA<AddressLoading>());
      expect(provider.isLoading, isTrue);
    });

    test('should transition to AddressLoaded on successful stream event', () async {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress, testAddress2]));
      await Future.microtask(() {});

      expect(provider.state, isA<AddressLoaded>());
      final loaded = provider.state as AddressLoaded;
      expect(loaded.addresses.length, 2);
      expect(loaded.defaultAddress, testAddress); // testAddress has isDefault: true
    });

    test('should expose empty list and no default when stream emits []', () async {
      provider.initialize('user-001');
      streamCtrl.add(const Right([]));
      await Future.microtask(() {});

      expect(provider.state, isA<AddressLoaded>());
      expect(provider.addresses, isEmpty);
      expect(provider.defaultAddress, isNull);
    });

    test('should transition to AddressError on stream failure', () async {
      provider.initialize('user-001');
      streamCtrl.add(Left(FirestoreFailure(
        message: 'خطأ في الاتصال',
        code: 'unavailable',
      )));
      await Future.microtask(() {});

      expect(provider.state, isA<AddressError>());
    });

    test('should not re-subscribe if same userId and already subscribed', () {
      provider.initialize('user-001');
      provider.initialize('user-001'); // second call, same user
      verify(mockWatchAddresses.call(any)).called(1);
    });
  });

  // ─── addAddress() ─────────────────────────────────────────────────────────

  group('addAddress()', () {
    setUp(() {
      provider.initialize('user-001');
      streamCtrl.add(const Right([]));
    });

    test('should return true and restore loaded state on success', () async {
      when(mockAddAddress.call(any))
          .thenAnswer((_) async => Right(testAddress));

      await Future.microtask(() {});
      final result = await provider.addAddress(testAddress);

      expect(result, isTrue);
    });

    test('should return false and transition to AddressError on failure', () async {
      when(mockAddAddress.call(any)).thenAnswer((_) async =>
          Left(FirestoreFailure(message: 'فشل الحفظ', code: 'write-failed')));

      await Future.microtask(() {});
      final result = await provider.addAddress(testAddress);

      expect(result, isFalse);
      expect(provider.state, isA<AddressError>());
    });
  });

  // ─── updateAddress() ──────────────────────────────────────────────────────

  group('updateAddress()', () {
    setUp(() {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress]));
    });

    test('should return true on success', () async {
      when(mockUpdateAddress.call(any))
          .thenAnswer((_) async => Right(testAddress));

      await Future.microtask(() {});
      final result = await provider.updateAddress(testAddress);
      expect(result, isTrue);
    });

    test('should return false and set error on failure', () async {
      when(mockUpdateAddress.call(any)).thenAnswer((_) async =>
          Left(FirestoreFailure(message: 'تعذر التحديث', code: 'update-failed')));

      await Future.microtask(() {});
      final result = await provider.updateAddress(testAddress);

      expect(result, isFalse);
      expect(provider.state, isA<AddressError>());
    });
  });

  // ─── deleteAddress() ──────────────────────────────────────────────────────

  group('deleteAddress()', () {
    setUp(() {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress, testAddress2]));
    });

    test('should return true on success', () async {
      when(mockDeleteAddress.call(any))
          .thenAnswer((_) async => const Right(null));

      await Future.microtask(() {});
      final result = await provider.deleteAddress(
        userId: 'user-001',
        addressId: 'addr-001',
      );
      expect(result, isTrue);
    });

    test('should return false on failure', () async {
      when(mockDeleteAddress.call(any)).thenAnswer((_) async =>
          Left(FirestoreFailure(message: 'خطأ في الحذف', code: 'delete-failed')));

      await Future.microtask(() {});
      final result = await provider.deleteAddress(
        userId: 'user-001',
        addressId: 'addr-001',
      );
      expect(result, isFalse);
    });
  });

  // ─── setDefaultAddress() ──────────────────────────────────────────────────

  group('setDefaultAddress()', () {
    setUp(() {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress, testAddress2]));
    });

    test('should return true on success', () async {
      when(mockSetDefault.call(any))
          .thenAnswer((_) async => const Right(null));

      await Future.microtask(() {});
      final result = await provider.setDefaultAddress(
        userId: 'user-001',
        addressId: 'addr-002',
      );
      expect(result, isTrue);
    });

    test('should return false on failure', () async {
      when(mockSetDefault.call(any)).thenAnswer((_) async =>
          Left(FirestoreFailure(message: 'خطأ', code: 'err')));

      await Future.microtask(() {});
      final result = await provider.setDefaultAddress(
        userId: 'user-001',
        addressId: 'addr-002',
      );
      expect(result, isFalse);
    });
  });

  // ─── clearError() & retry() ───────────────────────────────────────────────

  group('clearError()', () {
    test('should restore previous list when available', () async {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress]));
      await Future.microtask(() {});

      // Trigger error
      when(mockAddAddress.call(any)).thenAnswer((_) async =>
          Left(FirestoreFailure(message: 'err', code: 'e')));
      await provider.addAddress(testAddress);
      expect(provider.state, isA<AddressError>());

      provider.clearError();
      expect(provider.state, isA<AddressLoaded>());
      expect(provider.addresses, [testAddress]);
    });

    test('should reset to Initial when no previous data', () async {
      provider.initialize('user-001');
      streamCtrl.add(Left(FirestoreFailure(message: 'err', code: 'e')));
      await Future.microtask(() {});

      expect(provider.state, isA<AddressError>());
      provider.clearError();
      expect(provider.state, isA<AddressInitial>());
    });
  });

  // ─── Convenience Getters ─────────────────────────────────────────────────

  group('Convenience getters', () {
    test('addresses returns list from AddressMutating state', () async {
      provider.initialize('user-001');
      streamCtrl.add(Right([testAddress]));
      await Future.microtask(() {});

      when(mockAddAddress.call(any))
          .thenAnswer((_) async {
            await Future.delayed(const Duration(milliseconds: 10));
            return Right(testAddress);
          });

      final future = provider.addAddress(testAddress);
      // Should be in Mutating now with previous list still accessible
      expect(provider.addresses, isNotEmpty);
      await future;
    });

    test('defaultAddress falls back to first address when no isDefault=true', () async {
      const noDefault = AddressEntity(
        id: 'x', userId: 'u', label: 'l', addressLine1: 's',
        latitude: 0, longitude: 0, isDefault: false,
      );
      provider.initialize('user-001');
      streamCtrl.add(Right([noDefault]));
      await Future.microtask(() {});

      // firstWhere with orElse returns list.first
      expect(provider.defaultAddress, noDefault);
    });
  });
}
