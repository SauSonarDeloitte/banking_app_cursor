import '../repositories/transfers_repository.dart';

class ExecuteTransferUseCase {
  const ExecuteTransferUseCase(this._repo);

  final TransfersRepository _repo;

  Future<void> call({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? note,
  }) {
    return _repo.transferBetweenOwnAccounts(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      note: note,
    );
  }
}

