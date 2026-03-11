import 'package:bloc/bloc.dart';

import '../../domain/repositories/accounts_repository.dart';
import '../../domain/usecases/get_accounts_usecase.dart';
import '../../domain/usecases/get_recent_transactions_usecase.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required AccountsRepository repository})
      : _getAccounts = GetAccountsUseCase(repository),
        _getRecentTransactions = GetRecentTransactionsUseCase(repository),
        super(const DashboardState.idle());

  final GetAccountsUseCase _getAccounts;
  final GetRecentTransactionsUseCase _getRecentTransactions;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading));
    try {
      final accountsFuture = _getAccounts();
      final txFuture = _getRecentTransactions(limit: 12);
      final accounts = await accountsFuture;
      final txs = await txFuture;
      emit(
        state.copyWith(
          status: DashboardStatus.ready,
          accounts: accounts,
          recentTransactions: txs,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: DashboardStatus.failure, message: e.toString()));
    }
  }
}

