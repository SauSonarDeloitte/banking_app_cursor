import 'package:equatable/equatable.dart';

import '../../domain/entities/biller.dart';

class BillPaymentsState extends Equatable {
  const BillPaymentsState({
    required this.status,
    this.billers = const [],
    this.message,
  });

  const BillPaymentsState.idle() : this(status: BillPaymentsStatus.idle);

  final BillPaymentsStatus status;
  final List<Biller> billers;
  final String? message;

  BillPaymentsState copyWith({
    BillPaymentsStatus? status,
    List<Biller>? billers,
    String? message,
  }) {
    return BillPaymentsState(
      status: status ?? this.status,
      billers: billers ?? this.billers,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, billers, message];
}

enum BillPaymentsStatus { idle, loading, ready, failure, paying }

