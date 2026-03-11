import 'package:equatable/equatable.dart';

import '../../domain/entities/bank_card.dart';

class CardsState extends Equatable {
  const CardsState({
    required this.status,
    this.cards = const [],
    this.message,
  });

  const CardsState.idle() : this(status: CardsStatus.idle);

  final CardsStatus status;
  final List<BankCard> cards;
  final String? message;

  CardsState copyWith({
    CardsStatus? status,
    List<BankCard>? cards,
    String? message,
  }) {
    return CardsState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, cards, message];
}

enum CardsStatus { idle, loading, ready, failure }

