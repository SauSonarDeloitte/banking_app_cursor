import 'package:bloc/bloc.dart';

import '../../../../core/helpers/currency_helper.dart';
import '../../domain/repositories/bill_payments_repository.dart';
import 'bill_payments_state.dart';

class BillPaymentsCubit extends Cubit<BillPaymentsState> {
  BillPaymentsCubit({required BillPaymentsRepository repository})
      : _repo = repository,
        super(const BillPaymentsState.idle());

  final BillPaymentsRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: BillPaymentsStatus.loading, message: null));
    try {
      final billers = await _repo.getBillers();
      emit(state.copyWith(status: BillPaymentsStatus.ready, billers: billers));
    } catch (e) {
      emit(state.copyWith(status: BillPaymentsStatus.failure, message: e.toString()));
    }
  }

  Future<void> pay({
    required String billerId,
    required String fromAccountId,
    required String amountInput,
    String? reference,
  }) async {
    final amount = CurrencyHelper.parseAmount(amountInput);
    if (amount == null) {
      emit(state.copyWith(message: 'Invalid amount.'));
      return;
    }
    emit(state.copyWith(status: BillPaymentsStatus.paying, message: null));
    try {
      await _repo.payBill(
        billerId: billerId,
        fromAccountId: fromAccountId,
        amount: amount,
        reference: reference,
      );
      await load();
    } catch (e) {
      emit(state.copyWith(status: BillPaymentsStatus.failure, message: e.toString()));
    } finally {
      if (state.status != BillPaymentsStatus.failure) {
        emit(state.copyWith(status: BillPaymentsStatus.ready));
      }
    }
  }
}

