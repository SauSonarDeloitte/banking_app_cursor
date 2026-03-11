import '../entities/bank_card.dart';

abstract interface class CardsRepository {
  Future<List<BankCard>> getCards();
  Future<BankCard> toggleFreeze(String cardId);
  Future<BankCard> updateMonthlyLimit(String cardId, double newLimit);
}

