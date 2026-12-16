import 'package:equatable/equatable.dart';
import '../../domain/entities/address_entity.dart';
import '../../core/errors/failures.dart';

/// Sealed state hierarchy for the address management flow.
///
/// Used by [AddressProvider] to drive all UI states:
/// loading, loaded, empty, error, and offline.
sealed class AddressState extends Equatable {
  const AddressState();
}

/// Initial state before any data is loaded.
final class AddressInitial extends AddressState {
  const AddressInitial();

  @override
  List<Object?> get props => [];
}

/// Async operation is in progress (fetch, add, update, delete).
final class AddressLoading extends AddressState {
  const AddressLoading();

  @override
  List<Object?> get props => [];
}

/// Addresses loaded successfully. May be empty.
final class AddressLoaded extends AddressState {
  const AddressLoaded({
    required this.addresses,
    this.defaultAddress,
  });

  final List<AddressEntity> addresses;

  /// Convenience: the current default, or null if none set.
  final AddressEntity? defaultAddress;

  bool get isEmpty => addresses.isEmpty;
  bool get hasDefault => defaultAddress != null;

  @override
  List<Object?> get props => [addresses, defaultAddress];
}

/// An address CRUD operation (add/update/delete) is in progress.
/// The existing list is still available for display.
final class AddressMutating extends AddressState {
  const AddressMutating({required this.addresses});

  final List<AddressEntity> addresses;

  @override
  List<Object?> get props => [addresses];
}

/// An operation failed. [failure] carries the user-facing Arabic message.
final class AddressError extends AddressState {
  const AddressError({
    required this.failure,
    this.previousAddresses,
  });

  final Failure failure;

  /// If not null, the UI can still show the previous list while showing error.
  final List<AddressEntity>? previousAddresses;

  String get message => failure.message;
  bool get hasPreviousData => previousAddresses != null;

  @override
  List<Object?> get props => [failure, previousAddresses];
}

/// Device is offline and no cached data is available.
final class AddressOffline extends AddressState {
  const AddressOffline();

  @override
  List<Object?> get props => [];
}
