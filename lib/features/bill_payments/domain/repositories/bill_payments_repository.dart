import '../entities/biller.dart';

abstract interface class BillPaymentsRepository {
  Future<List<Biller>> getBillers();
  Future<void> payBill({
    required String billerId,
    required String fromAccountId,
    required double amount,
    String? reference,
  });
}

