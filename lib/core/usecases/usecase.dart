import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// Base contract for single-shot asynchronous domain use cases.
///
/// Each use case encapsulates a single business action and returns either a
/// [Failure] (`Left`) or the expected result of type [T] (`Right`).
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Base contract for reactive / real-time domain use cases backed by streams
/// (e.g., Firestore snapshots, WebSockets, or local reactive databases).
abstract class StreamUseCase<T, Params> {
  Stream<Either<Failure, T>> call(Params params);
}

/// Parameter placeholder for use cases that do not require input arguments.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
