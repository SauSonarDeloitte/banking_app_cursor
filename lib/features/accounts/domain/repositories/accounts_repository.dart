import '../entities/bank_account.dart';
import '../entities/transaction.dart';

abstract interface class AccountsRepository {
  Future<List<BankAccount>> getAccounts();
  Future<List<BankTransaction>> getRecentTransactions({int limit});
}

