import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';

/// Isolates FirebaseAuth inside the Data layer so Domain and UI never depend on SDK types.
abstract class AuthRemoteDataSource {
  Future<String> ensureSignedIn();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required this.firebaseAuth});

  final FirebaseAuth firebaseAuth;

  @override
  Future<String> ensureSignedIn() async {
    final existingUser = firebaseAuth.currentUser;
    if (existingUser != null) {
      return existingUser.uid;
    }

    final credential = await firebaseAuth.signInAnonymously();
    final user = credential.user;
    if (user == null) {
      throw const ServerException(
        message: 'Anonymous sign-in returned no user.',
      );
    }
    return user.uid;
  }
}
