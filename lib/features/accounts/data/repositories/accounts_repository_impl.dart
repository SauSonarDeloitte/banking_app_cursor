import '../../../../core/mock/mock_bank_store.dart';
import '../../domain/entities/bank_account.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/accounts_repository.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  AccountsRepositoryImpl(this._store);

  final MockBankStore _store;

  @override
  Future<List<BankAccount>> getAccounts() async {
    final accounts = await _store.getAccounts();
    return accounts
        .map(
          (a) => BankAccount(
            id: a.id,
            name: a.name,
            currency: a.currency,
            balance: a.balance,
            ibanMasked: a.ibanMasked,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<BankTransaction>> getRecentTransactions({int limit = 12}) async {
    final txs = await _store.getRecentTransactions(limit: limit);
    return txs
        .map(
          (t) => BankTransaction(
            id: t.id,
            accountId: t.accountId,
            title: t.title,
            subtitle: t.subtitle,
            amount: t.amount,
            currency: t.currency,
            createdAtLabel: t.createdAtLabel,
          ),
        )
        .toList(growable: false);
  }
}

