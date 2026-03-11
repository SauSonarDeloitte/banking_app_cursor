abstract interface class TransfersRepository {
  Future<void> transferBetweenOwnAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? note,
  });
}

