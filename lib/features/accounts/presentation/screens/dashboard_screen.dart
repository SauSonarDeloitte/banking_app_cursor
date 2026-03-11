import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/currency_helper.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          PopupMenuButton<_DashboardMenu>(
            onSelected: (value) async {
              switch (value) {
                case _DashboardMenu.refresh:
                  context.read<DashboardCubit>().load();
                  break;
                case _DashboardMenu.logout:
                  await context.read<AuthCubit>().logout();
                  if (context.mounted) context.go('/login');
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _DashboardMenu.refresh,
                child: Text('Refresh'),
              ),
              PopupMenuItem(
                value: _DashboardMenu.logout,
                child: Text('Logout'),
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state.status == DashboardStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == DashboardStatus.failure) {
            return Center(child: Text(state.message ?? 'Something went wrong'));
          }
          return RefreshIndicator(
            onRefresh: () => context.read<DashboardCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Accounts',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...state.accounts.map((a) {
                  return Card(
                    child: ListTile(
                      title: Text(a.name),
                      subtitle: Text(a.ibanMasked),
                      trailing: Text(
                        CurrencyHelper.formatAmount(a.balance, a.currency),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  'Recent activity',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (state.recentTransactions.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No transactions yet'),
                    ),
                  )
                else
                  ...state.recentTransactions.map((t) {
                    final amountText = CurrencyHelper.formatAmount(t.amount, t.currency);
                    final amountColor = t.isDebit
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary;
                    return Card(
                      child: ListTile(
                        title: Text(t.title),
                        subtitle: Text('${t.subtitle} • ${t.createdAtLabel}'),
                        trailing: Text(
                          amountText,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: amountColor),
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}

enum _DashboardMenu { refresh, logout }
