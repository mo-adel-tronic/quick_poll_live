import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quick_poll_live/core/error/exceptions.dart';
import 'package:quick_poll_live/core/error/failures.dart';
import 'package:quick_poll_live/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:quick_poll_live/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:quick_poll_live/features/auth/domain/entities/auth_user.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

void main() {
  late MockAuthRemoteDataSource mockDataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockDataSource = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remoteDataSource: mockDataSource);
  });

  group('AuthRepositoryImpl.ensureSignedIn', () {
    test('returns AuthUser when anonymous sign-in succeeds', () async {
      when(() => mockDataSource.ensureSignedIn())
          .thenAnswer((_) async => 'anon_uid_42');

      final result = await repository.ensureSignedIn();

      expect(
        result,
        const Right<Failure, AuthUser>(AuthUser(uid: 'anon_uid_42')),
      );
      verify(() => mockDataSource.ensureSignedIn()).called(1);
    });

    test(
      'maps network-request-failed FirebaseAuthException to NetworkFailure',
      () async {
        when(() => mockDataSource.ensureSignedIn()).thenThrow(
          FirebaseAuthException(
            code: 'network-request-failed',
            message: 'A network error occurred.',
          ),
        );

        final result = await repository.ensureSignedIn();

        expect(
          result,
          const Left<Failure, AuthUser>(
            NetworkFailure('Check your internet connection and try again.'),
          ),
        );
      },
    );

    test(
      'maps FirebaseAuthException to ServerFailure with error message',
      () async {
        when(() => mockDataSource.ensureSignedIn()).thenThrow(
          FirebaseAuthException(
            code: 'operation-not-allowed',
            message: 'Anonymous auth is disabled.',
          ),
        );

        final result = await repository.ensureSignedIn();

        expect(
          result,
          const Left<Failure, AuthUser>(
            ServerFailure('Anonymous auth is disabled.'),
          ),
        );
      },
    );

    test('maps ServerException to ServerFailure', () async {
      when(() => mockDataSource.ensureSignedIn()).thenThrow(
        const ServerException(message: 'Anonymous sign-in returned no user.'),
      );

      final result = await repository.ensureSignedIn();

      expect(
        result,
        const Left<Failure, AuthUser>(
          ServerFailure('Anonymous sign-in returned no user.'),
        ),
      );
    });
  });
}
