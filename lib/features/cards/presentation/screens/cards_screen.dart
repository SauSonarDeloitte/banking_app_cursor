import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/service_locator.dart';
import '../../../../core/helpers/currency_helper.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../cubit/cards_cubit.dart';
import '../cubit/cards_state.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CardsCubit>(
      create: (_) => sl<CardsCubit>()..load(),
      child: const _CardsView(),
    );
  }
}

class _CardsView extends StatelessWidget {
  const _CardsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cards')),
      body: BlocConsumer<CardsCubit, CardsState>(
        listenWhen: (p, n) => p.message != n.message && n.message != null,
        listener: (context, state) {
          final msg = state.message;
          if (msg == null) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        },
        builder: (context, state) {
          if (state.status == CardsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == CardsStatus.failure) {
            return Center(child: Text(state.message ?? 'Failed to load cards'));
          }
          if (state.cards.isEmpty) {
            return const EmptyStateView(
              title: 'No cards',
              subtitle: 'Your cards will appear here.',
              icon: Icons.credit_card_outlined,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...state.cards.map((c) {
                return Card(
                  child: ListTile(
                    title: Text('${c.name} •••• ${c.last4}'),
                    subtitle: Text('${c.network} • Monthly limit ${CurrencyHelper.formatAmount(c.monthlyLimit, c.currency)}'),
                    trailing: Switch(
                      value: !c.isFrozen,
                      onChanged: (_) => context.read<CardsCubit>().toggleFreeze(c.id),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

