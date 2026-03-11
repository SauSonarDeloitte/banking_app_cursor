import 'package:bloc/bloc.dart';

import '../../domain/repositories/cards_repository.dart';
import 'cards_state.dart';

class CardsCubit extends Cubit<CardsState> {
  CardsCubit({required CardsRepository repository})
      : _repo = repository,
        super(const CardsState.idle());

  final CardsRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: CardsStatus.loading, message: null));
    try {
      final cards = await _repo.getCards();
      emit(state.copyWith(status: CardsStatus.ready, cards: cards));
    } catch (e) {
      emit(state.copyWith(status: CardsStatus.failure, message: e.toString()));
    }
  }

  Future<void> toggleFreeze(String cardId) async {
    try {
      await _repo.toggleFreeze(cardId);
      await load();
    } catch (e) {
      emit(state.copyWith(message: e.toString()));
    }
  }
}

