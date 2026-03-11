import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_user.dart';

class AuthState extends Equatable {
  const AuthState._({required this.status, this.user});

  const AuthState.unauthenticated() : this._(status: AuthStatus.unauthenticated);

  const AuthState.authenticated(AuthUser user)
      : this._(status: AuthStatus.authenticated, user: user);

  final AuthStatus status;
  final AuthUser? user;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user];
}

enum AuthStatus { unauthenticated, authenticated }

