import 'package:equatable/equatable.dart';

class BankCard extends Equatable {
  const BankCard({
    required this.id,
    required this.name,
    required this.last4,
    required this.network,
    required this.isFrozen,
    required this.monthlyLimit,
    required this.currency,
  });

  final String id;
  final String name;
  final String last4;
  final String network;
  final bool isFrozen;
  final double monthlyLimit;
  final String currency;

  @override
  List<Object?> get props => [id, name, last4, network, isFrozen, monthlyLimit, currency];
}

