import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/errors/failures.dart';
import '../../core/logger/app_logger.dart';
import '../../domain/entities/address_entity.dart';
import '../../domain/usecases/address/add_address_usecase.dart';
import '../../domain/usecases/address/delete_address_usecase.dart';
import '../../domain/usecases/address/get_addresses_usecase.dart';
import '../../domain/usecases/address/get_default_address_usecase.dart';
import '../../domain/usecases/address/set_default_address_usecase.dart';
import '../../domain/usecases/address/update_address_usecase.dart';
import '../../domain/usecases/address/watch_addresses_usecase.dart';
import 'address_state.dart';

/// State management for the address management module.
///
/// Provides real-time address list updates via [watchAddresses], atomic
/// CRUD operations, and default address management.
///
/// ─── State Machine ────────────────────────────────────────────────────
/// AddressInitial
///   ↓ initialize(userId)
/// AddressLoading
///   ↓ stream emits
/// AddressLoaded ← real-time updates
///   ↓ add/update/delete
/// AddressMutating (list still visible)
///   ↓ success
/// AddressLoaded (refreshed)
///   ↓ failure
/// AddressError (optional previous list)
class AddressProvider extends ChangeNotifier {
  AddressProvider({
    required AddAddressUseCase addAddress,
    required UpdateAddressUseCase updateAddress,
    required DeleteAddressUseCase deleteAddress,
    required SetDefaultAddressUseCase setDefaultAddress,
    required WatchAddressesUseCase watchAddresses,
    // Kept in signature to avoid DI changes — reserved for future use:
    GetAddressesUseCase? getAddresses,
    GetDefaultAddressUseCase? getDefaultAddress,
  })  : _addAddress = addAddress,
        _updateAddress = updateAddress,
        _deleteAddress = deleteAddress,
        _setDefaultAddress = setDefaultAddress,
        _watchAddresses = watchAddresses;


  final AddAddressUseCase _addAddress;
  final UpdateAddressUseCase _updateAddress;
  final DeleteAddressUseCase _deleteAddress;
  final SetDefaultAddressUseCase _setDefaultAddress;
  final WatchAddressesUseCase _watchAddresses;

  static const String _tag = 'AddressProvider';

  AddressState _state = const AddressInitial();
  AddressState get state => _state;

  String? _currentUserId;
  StreamSubscription<dynamic>? _addressSubscription;

  // ─── Convenience Getters ─────────────────────────────────────────────

  bool get isLoading =>
      _state is AddressLoading || _state is AddressMutating;

  List<AddressEntity> get addresses => switch (_state) {
        AddressLoaded s => s.addresses,
        AddressMutating s => s.addresses,
        AddressError s => s.previousAddresses ?? [],
        _ => [],
      };

  AddressEntity? get defaultAddress => switch (_state) {
        AddressLoaded s => s.defaultAddress,
        _ => null,
      };

  // ─── Lifecycle ───────────────────────────────────────────────────────

  /// Start real-time address stream for [userId].
  ///
  /// Safe to call multiple times — stops previous subscription first.
  void initialize(String userId) {
    if (_currentUserId == userId && _addressSubscription != null) return;
    _currentUserId = userId;
    _setState(const AddressLoading());
    _subscribeToAddresses(userId);
  }

  void _subscribeToAddresses(String userId) {
    _addressSubscription?.cancel();
    _addressSubscription = _watchAddresses
        .call(userId)
        .listen(
          (result) {
            result.fold(
              (failure) {
                AppLogger.error('watchAddresses failure: ${failure.message}',
                    tag: _tag);
                _setState(AddressError(
                  failure: failure,
                  previousAddresses: addresses.isEmpty ? null : addresses,
                ));
              },
              (list) {
                final defaultAddr = list.isEmpty
                    ? null
                    : list.firstWhere(
                        (a) => a.isDefault,
                        orElse: () => list.first,
                      );
                _setState(AddressLoaded(
                  addresses: list,
                  defaultAddress: defaultAddr,
                ));
              },
            );
          },
          onError: (Object error) {
            AppLogger.error('watchAddresses stream error',
                tag: _tag, error: error);
            _setState(AddressError(
              failure: FirestoreFailure.unknown(),
              previousAddresses: addresses.isEmpty ? null : addresses,
            ));
          },
        );
  }

  /// Stop stream and reset to initial state. Call on user sign-out.
  @override
  void dispose() {
    _addressSubscription?.cancel();
    _addressSubscription = null;
    _currentUserId = null;
    _state = const AddressInitial();
    super.dispose();
  }

  // ─── CRUD Operations ─────────────────────────────────────────────────

  /// Add a new address. Returns true on success.
  Future<bool> addAddress(AddressEntity address) async {
    AppLogger.info('addAddress: label=${address.label}', tag: _tag);
    _setState(AddressMutating(addresses: addresses));

    final result =
        await _addAddress.call(AddAddressParams(address: address));

    return result.fold(
      (failure) {
        _setState(AddressError(
          failure: failure,
          previousAddresses: addresses,
        ));
        return false;
      },
      (added) {
        AppLogger.info('addAddress success: id=${added.id}', tag: _tag);
        // Stream will update state automatically
        return true;
      },
    );
  }

  /// Update an existing address. Returns true on success.
  Future<bool> updateAddress(AddressEntity address) async {
    AppLogger.info('updateAddress: id=${address.id}', tag: _tag);
    _setState(AddressMutating(addresses: addresses));

    final result =
        await _updateAddress.call(UpdateAddressParams(address: address));

    return result.fold(
      (failure) {
        _setState(AddressError(
          failure: failure,
          previousAddresses: addresses,
        ));
        return false;
      },
      (updated) {
        AppLogger.info('updateAddress success', tag: _tag);
        return true;
      },
    );
  }

  /// Permanently delete an address by ID. Returns true on success.
  Future<bool> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    AppLogger.info('deleteAddress: id=$addressId', tag: _tag);
    _setState(AddressMutating(addresses: addresses));

    final result = await _deleteAddress.call(
      DeleteAddressParams(userId: userId, addressId: addressId),
    );

    return result.fold(
      (failure) {
        _setState(AddressError(
          failure: failure,
          previousAddresses: addresses,
        ));
        return false;
      },
      (_) {
        AppLogger.info('deleteAddress success', tag: _tag);
        return true;
      },
    );
  }

  /// Set [addressId] as the default address for [userId].
  /// Returns true on success.
  Future<bool> setDefaultAddress({
    required String userId,
    required String addressId,
  }) async {
    AppLogger.info('setDefaultAddress: id=$addressId', tag: _tag);
    _setState(AddressMutating(addresses: addresses));

    final result = await _setDefaultAddress.call(
      SetDefaultAddressParams(userId: userId, addressId: addressId),
    );

    return result.fold(
      (failure) {
        _setState(AddressError(
          failure: failure,
          previousAddresses: addresses,
        ));
        return false;
      },
      (_) {
        AppLogger.info('setDefaultAddress success', tag: _tag);
        return true;
      },
    );
  }

  /// Retry after an error — re-subscribes to the stream.
  void retry() {
    if (_currentUserId != null) {
      _subscribeToAddresses(_currentUserId!);
    }
  }

  /// Clear error state without retry. Restores last known list.
  void clearError() {
    final current = _state;
    if (current is AddressError && current.hasPreviousData) {
      _setState(AddressLoaded(addresses: current.previousAddresses!));
    } else {
      _setState(const AddressInitial());
    }
  }

  // ─── Private Helpers ─────────────────────────────────────────────────

  void _setState(AddressState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
