import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/service_locator.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../accounts/presentation/cubit/dashboard_cubit.dart';
import '../cubit/bill_payments_cubit.dart';
import '../cubit/bill_payments_state.dart';

class BillPaymentsScreen extends StatelessWidget {
  const BillPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BillPaymentsCubit>(
      create: (_) => sl<BillPaymentsCubit>()..load(),
      child: const _BillPaymentsView(),
    );
  }
}

class _BillPaymentsView extends StatelessWidget {
  const _BillPaymentsView();

  @override
  Widget build(BuildContext context) {
    final accounts = context.select((DashboardCubit c) => c.state.accounts);

    return Scaffold(
      appBar: AppBar(title: const Text('Bill payments')),
      body: BlocConsumer<BillPaymentsCubit, BillPaymentsState>(
        listenWhen: (p, n) => p.message != n.message && n.message != null,
        listener: (context, state) {
          final msg = state.message;
          if (msg == null) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        },
        builder: (context, state) {
          if (state.status == BillPaymentsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == BillPaymentsStatus.failure) {
            return Center(child: Text(state.message ?? 'Failed to load billers'));
          }
          if (state.billers.isEmpty) {
            return const EmptyStateView(
              title: 'No billers',
              subtitle: 'Saved billers will show up here.',
              icon: Icons.receipt_long_outlined,
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...state.billers.map((b) {
                return Card(
                  child: ListTile(
                    title: Text(b.name),
                    subtitle: Text(b.category),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: accounts.isEmpty
                        ? null
                        : () async {
                            await _debugLogPayBillOpen();
                            final cubit = context.read<BillPaymentsCubit>();
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => BlocProvider<BillPaymentsCubit>.value(
                                value: cubit,
                                child: _PayBillSheet(
                                  billerId: b.id,
                                  billerName: b.name,
                                ),
                              ),
                            );
                          },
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

Future<void> _debugLogPayBillOpen() async {
  // #region agent log
  const logPath = 'debug-af9d5b.log';
  const sessionId = 'af9d5b';
  final line = jsonEncode({
    'sessionId': sessionId,
    'runId': 'bill-pay-pre-fix',
    'hypothesisId': 'H1',
    'location': 'bill_payments_screen.dart:_BillPaymentsView.onTap',
    'message': 'Opening PayBill sheet from BillPaymentsScreen',
    'data': {
      'timestamp': DateTime.now().toIso8601String(),
    },
    'timestamp': DateTime.now().millisecondsSinceEpoch,
  });
  try {
    await File(logPath).writeAsString('$line\n', mode: FileMode.append);
  } catch (_) {
    // Swallow logging errors (e.g. read-only file system on device).
  }
  // #endregion
}

class _PayBillSheet extends StatefulWidget {
  const _PayBillSheet({required this.billerId, required this.billerName});

  final String billerId;
  final String billerName;

  @override
  State<_PayBillSheet> createState() => _PayBillSheetState();
}

class _PayBillSheetState extends State<_PayBillSheet> {
  String? _fromAccountId;
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.select((DashboardCubit c) => c.state.accounts);
    _fromAccountId ??= accounts.isNotEmpty ? accounts.first.id : null;

    final paying = context.select((BillPaymentsCubit c) => c.state.status) == BillPaymentsStatus.paying;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.billerName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _fromAccountId,
            decoration: const InputDecoration(labelText: 'Pay from'),
            items: accounts
                .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                .toList(growable: false),
            onChanged: paying ? null : (v) => setState(() => _fromAccountId = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount'),
            enabled: !paying,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _referenceController,
            decoration: const InputDecoration(labelText: 'Reference (optional)'),
            enabled: !paying,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: paying || _fromAccountId == null
                ? null
                : () async {
                    await context.read<BillPaymentsCubit>().pay(
                          billerId: widget.billerId,
                          fromAccountId: _fromAccountId!,
                          amountInput: _amountController.text,
                          reference: _referenceController.text,
                        );
                    if (context.mounted) {
                      await context.read<DashboardCubit>().load();
                      Navigator.of(context).pop();
                    }
                  },
            child: paying
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Pay'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

