import 'package:bloc/bloc.dart';

import '../../../../core/helpers/currency_helper.dart';
import '../../domain/repositories/transfers_repository.dart';
import '../../domain/usecases/execute_transfer_usecase.dart';
import 'transfer_state.dart';

class TransferCubit extends Cubit<TransferState> {
  TransferCubit({required TransfersRepository repository})
      : _executeTransfer = ExecuteTransferUseCase(repository),
        super(const TransferState.idle());

  final ExecuteTransferUseCase _executeTransfer;

  void setFromAccount(String? id) => emit(state.copyWith(fromAccountId: id));
  void setToAccount(String? id) => emit(state.copyWith(toAccountId: id));
  void setAmountInput(String value) => emit(state.copyWith(amountInput: value));
  void setNote(String value) => emit(state.copyWith(note: value));

  Future<void> submit() async {
    final from = state.fromAccountId;
    final to = state.toAccountId;
    final amount = CurrencyHelper.parseAmount(state.amountInput);
    if (from == null || to == null || amount == null) {
      emit(state.copyWith(status: TransferStatus.failure, message: 'Please complete the form.'));
      return;
    }
    emit(state.copyWith(status: TransferStatus.submitting, message: null));
    try {
      await _executeTransfer(
        fromAccountId: from,
        toAccountId: to,
        amount: amount,
        note: state.note,
      );
      emit(state.copyWith(status: TransferStatus.success));
    } catch (e) {
      emit(state.copyWith(status: TransferStatus.failure, message: e.toString()));
    } finally {
      emit(state.copyWith(status: TransferStatus.idle));
    }
  }
}

