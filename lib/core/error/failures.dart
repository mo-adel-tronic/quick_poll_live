import 'package:equatable/equatable.dart';

/// Base class for domain-level failures returned on the `Left` side of
/// `Either<Failure, T>`.
///
/// Extending [Equatable] ensures predictable value equality in BLoC states
/// and unit tests.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Failure representing an error returned by a remote API or backend service.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// Failure representing a local storage or cache read/write error.
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Failure representing a missing or unstable network connection.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}
