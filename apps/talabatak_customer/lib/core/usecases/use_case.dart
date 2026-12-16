import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../errors/failures.dart';

/// Base contract for all use cases in Talabatak.
///
/// [Output] is the return type on success.
/// [Params] is the input parameters type (use [NoParams] for use cases with no input).
abstract interface class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Use case contract for stream-based use cases.
abstract interface class StreamUseCase<Output, Params> {
  Stream<Output> call(Params params);
}

/// Placeholder parameter for use cases that require no input.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
