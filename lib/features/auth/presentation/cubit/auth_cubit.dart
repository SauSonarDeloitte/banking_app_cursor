import 'package:bloc/bloc.dart';

import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        _login = LoginUseCase(authRepository),
        _logout = LogoutUseCase(authRepository),
        super(
          authRepository.isAuthenticated && authRepository.currentUser != null
              ? AuthState.authenticated(authRepository.currentUser!)
              : const AuthState.unauthenticated(),
        );

  final AuthRepository _authRepository;
  final LoginUseCase _login;
  final LogoutUseCase _logout;

  Future<void> login({required String email, required String password}) async {
    final user = await _login(email: email, password: password);
    emit(AuthState.authenticated(user));
  }

  Future<void> logout() async {
    await _logout();
    emit(const AuthState.unauthenticated());
  }

  AuthRepository get repo => _authRepository;
}

