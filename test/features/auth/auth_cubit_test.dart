import 'package:flutter_test/flutter_test.dart';

import 'package:banking_app_cursor/core/mock/mock_bank_store.dart';
import 'package:banking_app_cursor/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:banking_app_cursor/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:banking_app_cursor/features/auth/presentation/cubit/auth_state.dart';

void main() {
  test('AuthCubit emits authenticated then unauthenticated', () async {
    final store = MockBankStore();
    final repo = AuthRepositoryImpl(store);
    final cubit = AuthCubit(authRepository: repo);

    expect(cubit.state.status, AuthStatus.unauthenticated);

    await cubit.login(email: 'demo@bank.com', password: 'pw');
    expect(cubit.state.status, AuthStatus.authenticated);
    expect(cubit.state.user?.email, 'demo@bank.com');

    await cubit.logout();
    expect(cubit.state.status, AuthStatus.unauthenticated);
  });
}

