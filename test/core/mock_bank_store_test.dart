import 'package:flutter_test/flutter_test.dart';

import 'package:banking_app_cursor/core/mock/mock_bank_store.dart';

void main() {
  test('Transfer updates balances and creates transactions', () async {
    final store = MockBankStore();
    await store.login(email: 'a@b.com', password: 'x');

    final accountsBefore = await store.getAccounts();
    final from = accountsBefore.first;
    final to = accountsBefore.last;
    final fromBalanceBefore = from.balance;
    final toBalanceBefore = to.balance;

    await store.transferBetweenOwnAccounts(
      fromAccountId: from.id,
      toAccountId: to.id,
      amount: 10.5,
      note: 'Test transfer',
    );

    final accountsAfter = await store.getAccounts();
    final fromAfter = accountsAfter.firstWhere((a) => a.id == from.id);
    final toAfter = accountsAfter.firstWhere((a) => a.id == to.id);

    expect(fromAfter.balance, closeTo(fromBalanceBefore - 10.5, 0.0001));
    expect(toAfter.balance, closeTo(toBalanceBefore + 10.5, 0.0001));

    final recent = await store.getRecentTransactions(limit: 2);
    expect(recent.length, 2);
  });

  test('Bill payment debits account and creates transaction', () async {
    final store = MockBankStore();
    await store.login(email: 'a@b.com', password: 'x');

    final billers = await store.getBillers();
    final accountsBefore = await store.getAccounts();
    final account = accountsBefore.first;
    final balanceBefore = account.balance;

    await store.payBill(
      billerId: billers.first.id,
      fromAccountId: account.id,
      amount: 5.25,
      reference: 'INV-1',
    );

    final accountsAfter = await store.getAccounts();
    final after = accountsAfter.firstWhere((a) => a.id == account.id);
    expect(after.balance, closeTo(balanceBefore - 5.25, 0.0001));

    final recent = await store.getRecentTransactions(limit: 1);
    expect(recent.first.amount, lessThan(0));
  });
}

