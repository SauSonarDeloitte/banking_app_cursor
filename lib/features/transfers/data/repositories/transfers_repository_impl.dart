import '../../../../core/mock/mock_bank_store.dart';
import '../../domain/repositories/transfers_repository.dart';

class TransfersRepositoryImpl implements TransfersRepository {
  TransfersRepositoryImpl(this._store);

  final MockBankStore _store;

  @override
  Future<void> transferBetweenOwnAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? note,
  }) {
    return _store.transferBetweenOwnAccounts(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      note: note,
    );
  }
}

