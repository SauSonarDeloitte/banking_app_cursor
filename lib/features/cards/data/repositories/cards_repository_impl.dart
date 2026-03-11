import '../../../../core/mock/mock_bank_store.dart';
import '../../domain/entities/bank_card.dart';
import '../../domain/repositories/cards_repository.dart';

class CardsRepositoryImpl implements CardsRepository {
  CardsRepositoryImpl(this._store);

  final MockBankStore _store;

  @override
  Future<List<BankCard>> getCards() async {
    final cards = await _store.getCards();
    return cards
        .map(
          (c) => BankCard(
            id: c.id,
            name: c.name,
            last4: c.last4,
            network: c.network,
            isFrozen: c.isFrozen,
            monthlyLimit: c.monthlyLimit,
            currency: c.currency,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<BankCard> toggleFreeze(String cardId) async {
    final c = await _store.toggleCardFreeze(cardId);
    return BankCard(
      id: c.id,
      name: c.name,
      last4: c.last4,
      network: c.network,
      isFrozen: c.isFrozen,
      monthlyLimit: c.monthlyLimit,
      currency: c.currency,
    );
  }

  @override
  Future<BankCard> updateMonthlyLimit(String cardId, double newLimit) async {
    final c = await _store.updateCardMonthlyLimit(cardId, newLimit);
    return BankCard(
      id: c.id,
      name: c.name,
      last4: c.last4,
      network: c.network,
      isFrozen: c.isFrozen,
      monthlyLimit: c.monthlyLimit,
      currency: c.currency,
    );
  }
}

