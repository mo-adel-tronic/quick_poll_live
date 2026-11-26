import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_user.dart';

/// Domain contract for anonymous authentication; keeps Firebase out of domain/.
abstract class AuthRepository {
  Future<Either<Failure, AuthUser>> ensureSignedIn();
}
