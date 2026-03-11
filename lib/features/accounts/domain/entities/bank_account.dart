import 'package:equatable/equatable.dart';

class BankAccount extends Equatable {
  const BankAccount({
    required this.id,
    required this.name,
    required this.currency,
    required this.balance,
    required this.ibanMasked,
  });

  final String id;
  final String name;
  final String currency;
  final double balance;
  final String ibanMasked;

  @override
  List<Object?> get props => [id, name, currency, balance, ibanMasked];
}

