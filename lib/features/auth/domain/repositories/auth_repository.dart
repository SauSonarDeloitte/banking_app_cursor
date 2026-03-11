import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  bool get isAuthenticated;
  AuthUser? get currentUser;

  Future<AuthUser> login({required String email, required String password});
  Future<void> logout();
}

