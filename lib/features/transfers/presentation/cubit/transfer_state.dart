import 'package:equatable/equatable.dart';

class TransferState extends Equatable {
  const TransferState({
    required this.status,
    this.fromAccountId,
    this.toAccountId,
    this.amountInput = '',
    this.note = '',
    this.message,
  });

  const TransferState.idle() : this(status: TransferStatus.idle);

  final TransferStatus status;
  final String? fromAccountId;
  final String? toAccountId;
  final String amountInput;
  final String note;
  final String? message;

  bool get canSubmit =>
      fromAccountId != null && toAccountId != null && fromAccountId != toAccountId && amountInput.trim().isNotEmpty;

  TransferState copyWith({
    TransferStatus? status,
    String? fromAccountId,
    String? toAccountId,
    String? amountInput,
    String? note,
    String? message,
  }) {
    return TransferState(
      status: status ?? this.status,
      fromAccountId: fromAccountId ?? this.fromAccountId,
      toAccountId: toAccountId ?? this.toAccountId,
      amountInput: amountInput ?? this.amountInput,
      note: note ?? this.note,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, fromAccountId, toAccountId, amountInput, note, message];
}

enum TransferStatus { idle, submitting, success, failure }

