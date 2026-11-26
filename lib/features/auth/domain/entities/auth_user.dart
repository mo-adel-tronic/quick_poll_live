import 'package:equatable/equatable.dart';

/// Pure Dart representation of the currently signed-in anonymous participant.
class AuthUser extends Equatable {
  const AuthUser({required this.uid});

  final String uid;

  @override
  List<Object?> get props => [uid];
}
