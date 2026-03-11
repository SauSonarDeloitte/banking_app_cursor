import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/service_locator.dart';
import '../../../accounts/presentation/cubit/dashboard_cubit.dart';
import '../../../accounts/presentation/cubit/dashboard_state.dart';
import '../cubit/transfer_cubit.dart';
import '../cubit/transfer_state.dart';

class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TransferCubit>(
      create: (_) => sl<TransferCubit>(),
      child: const _TransferView(),
    );
  }
}

class _TransferView extends StatelessWidget {
  const _TransferView();

  @override
  Widget build(BuildContext context) {
    final dashboardState = context.watch<DashboardCubit>().state;
    final accounts = dashboardState.accounts;

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: BlocListener<TransferCubit, TransferState>(
        listenWhen: (prev, next) => prev.message != next.message && next.message != null,
        listener: (context, state) {
          final msg = state.message;
          if (msg == null) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dashboardState.status == DashboardStatus.loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
            if (accounts.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No accounts available. Go back to Dashboard and refresh.'),
                ),
              )
            else
              _TransferForm(accountsCount: accounts.length),
          ],
        ),
      ),
    );
  }
}

class _TransferForm extends StatelessWidget {
  const _TransferForm({required this.accountsCount});

  final int accountsCount;

  @override
  Widget build(BuildContext context) {
    final accounts = context.select((DashboardCubit c) => c.state.accounts);
    final transferCubit = context.read<TransferCubit>();
    final state = context.watch<TransferCubit>().state;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: state.fromAccountId,
                  decoration: const InputDecoration(labelText: 'From account'),
                  items: accounts
                      .map(
                        (a) => DropdownMenuItem(
                          value: a.id,
                          child: Text(a.name),
                        ),
                      )
                      .toList(),
                  onChanged: transferCubit.setFromAccount,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: state.toAccountId,
                  decoration: const InputDecoration(labelText: 'To account'),
                  items: accounts
                      .map(
                        (a) => DropdownMenuItem(
                          value: a.id,
                          child: Text(a.name),
                        ),
                      )
                      .toList(),
                  onChanged: transferCubit.setToAccount,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: state.amountInput,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount'),
                  onChanged: transferCubit.setAmountInput,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: state.note,
                  decoration: const InputDecoration(labelText: 'Note (optional)'),
                  onChanged: transferCubit.setNote,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: !state.canSubmit || state.status == TransferStatus.submitting
              ? null
              : () async {
                  await context.read<TransferCubit>().submit();
                  // Refresh dashboard data so balances + tx update.
                  if (context.mounted) await context.read<DashboardCubit>().load();
                },
          child: state.status == TransferStatus.submitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Continue'),
        ),
        const SizedBox(height: 8),
        Text(
          accountsCount < 2 ? 'Add at least 2 accounts to transfer.' : 'Transfers are mocked and update your dashboard.',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

