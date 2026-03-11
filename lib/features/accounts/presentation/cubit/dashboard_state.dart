import 'package:equatable/equatable.dart';

import '../../domain/entities/bank_account.dart';
import '../../domain/entities/transaction.dart';

class DashboardState extends Equatable {
  const DashboardState({
    required this.status,
    this.accounts = const [],
    this.recentTransactions = const [],
    this.message,
  });

  const DashboardState.idle() : this(status: DashboardStatus.idle);

  final DashboardStatus status;
  final List<BankAccount> accounts;
  final List<BankTransaction> recentTransactions;
  final String? message;

  DashboardState copyWith({
    DashboardStatus? status,
    List<BankAccount>? accounts,
    List<BankTransaction>? recentTransactions,
    String? message,
  }) {
    return DashboardState(
      status: status ?? this.status,
      accounts: accounts ?? this.accounts,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, accounts, recentTransactions, message];
}

enum DashboardStatus { idle, loading, ready, failure }

