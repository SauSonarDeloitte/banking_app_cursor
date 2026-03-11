import '../entities/bank_account.dart';
import '../repositories/accounts_repository.dart';

class GetAccountsUseCase {
  const GetAccountsUseCase(this._repo);

  final AccountsRepository _repo;

  Future<List<BankAccount>> call() => _repo.getAccounts();
}

