import 'package:equatable/equatable.dart';

class BankTransaction extends Equatable {
  const BankTransaction({
    required this.id,
    required this.accountId,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.currency,
    required this.createdAtLabel,
  });

  final String id;
  final String accountId;
  final String title;
  final String subtitle;
  final double amount;
  final String currency;
  final String createdAtLabel;

  bool get isDebit => amount < 0;

  @override
  List<Object?> get props => [id, accountId, title, subtitle, amount, currency, createdAtLabel];
}

