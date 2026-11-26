import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/ensure_signed_in.dart';
import 'auth_state.dart';

/// Cubit fits single-shot flows without stream subscriptions or event transformers.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.ensureSignedIn}) : super(const AuthInitial());

  final EnsureSignedIn ensureSignedIn;

  Future<void> signInAnonymously() async {
    emit(const AuthLoading());
    final result = await ensureSignedIn(const NoParams());
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthAuthenticated(user)),
    );
  }
}
