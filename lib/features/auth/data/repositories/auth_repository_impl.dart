import '../../../../core/mock/mock_bank_store.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._store);

  final MockBankStore _store;

  @override
  bool get isAuthenticated => _store.isAuthenticated;

  @override
  AuthUser? get currentUser {
    final user = _store.currentUser;
    if (user == null) return null;
    return AuthUser(id: user.id, fullName: user.fullName, email: user.email);
  }

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    final user = await _store.login(email: email, password: password);
    return AuthUser(id: user.id, fullName: user.fullName, email: user.email);
  }

  @override
  Future<void> logout() => _store.logout();
}

