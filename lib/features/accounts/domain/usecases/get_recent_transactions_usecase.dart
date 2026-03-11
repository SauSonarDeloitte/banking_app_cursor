import '../entities/transaction.dart';
import '../repositories/accounts_repository.dart';

class GetRecentTransactionsUseCase {
  const GetRecentTransactionsUseCase(this._repo);

  final AccountsRepository _repo;

  Future<List<BankTransaction>> call({int limit = 12}) {
    return _repo.getRecentTransactions(limit: limit);
  }
}

