import '../../../../core/mock/mock_bank_store.dart';
import '../../domain/entities/biller.dart';
import '../../domain/repositories/bill_payments_repository.dart';

class BillPaymentsRepositoryImpl implements BillPaymentsRepository {
  BillPaymentsRepositoryImpl(this._store);

  final MockBankStore _store;

  @override
  Future<List<Biller>> getBillers() async {
    final billers = await _store.getBillers();
    return billers
        .map((b) => Biller(id: b.id, name: b.name, category: b.category))
        .toList(growable: false);
  }

  @override
  Future<void> payBill({
    required String billerId,
    required String fromAccountId,
    required double amount,
    String? reference,
  }) {
    return _store.payBill(
      billerId: billerId,
      fromAccountId: fromAccountId,
      amount: amount,
      reference: reference,
    );
  }
}

