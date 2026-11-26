/// Low-level exceptions thrown inside the Data layer (`datasources/`).
///
/// Repository implementations catch these exceptions and translate them into
/// domain-level [Failure] instances wrapped in `Either<Failure, T>`.
class ServerException implements Exception {
  const ServerException({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'ServerException(statusCode: $statusCode, message: $message)';
}

/// Exception thrown when reading from or writing to local cache storage fails.
class CacheException implements Exception {
  const CacheException({required this.message});

  final String message;

  @override
  String toString() => 'CacheException(message: $message)';
}

/// Exception thrown when a real-time data stream (e.g., WebSocket or Firestore)
/// emits an error or unexpectedly disconnects.
class RealtimeException implements Exception {
  const RealtimeException({required this.message});

  final String message;

  @override
  String toString() => 'RealtimeException(message: $message)';
}
