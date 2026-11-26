import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remoteDataSource});

  final AuthRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, AuthUser>> ensureSignedIn() async {
    try {
      final uid = await remoteDataSource.ensureSignedIn();
      return Right(AuthUser(uid: uid));
    } on FirebaseAuthException catch (e) {
      // Translate SDK-specific exceptions into domain Failures so callers stay SDK-agnostic.
      if (e.code == 'network-request-failed') {
        return const Left(
          NetworkFailure('Check your internet connection and try again.'),
        );
      }
      return Left(
        ServerFailure(e.message ?? 'Authentication failed (${e.code}).'),
      );
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e) {
      return Left(ServerFailure('Unexpected authentication error: $e'));
    }
  }
}
