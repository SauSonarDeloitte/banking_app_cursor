import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repo);

  final AuthRepository _repo;

  Future<AuthUser> call({required String email, required String password}) {
    return _repo.login(email: email, password: password);
  }
}

