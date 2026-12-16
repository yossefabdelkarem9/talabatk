import 'package:equatable/equatable.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading({this.progress = 0.0});
  final double progress;

  @override
  List<Object?> get props => [progress];
}

final class ProfileSuccess extends ProfileState {
  const ProfileSuccess({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}

final class ProfileError extends ProfileState {
  const ProfileError({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}
