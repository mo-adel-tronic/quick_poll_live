import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class EnsureSignedIn extends UseCase<AuthUser, NoParams> {
  EnsureSignedIn(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthUser>> call(NoParams params) {
    return _repository.ensureSignedIn();
  }
}
