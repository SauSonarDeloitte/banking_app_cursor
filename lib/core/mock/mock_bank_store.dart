import 'dart:math';

import '../helpers/date_helper.dart';

class MockBankUser {
  const MockBankUser({required this.id, required this.fullName, required this.email});

  final String id;
  final String fullName;
  final String email;
}

class MockBankAccount {
  const MockBankAccount({
    required this.id,
    required this.name,
    required this.currency,
    required this.balance,
    required this.ibanMasked,
  });

  final String id;
  final String name;
  final String currency;
  final double balance;
  final String ibanMasked;

  MockBankAccount copyWith({double? balance}) {
    return MockBankAccount(
      id: id,
      name: name,
      currency: currency,
      balance: balance ?? this.balance,
      ibanMasked: ibanMasked,
    );
  }
}

class MockBankTransaction {
  const MockBankTransaction({
    required this.id,
    required this.accountId,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.currency,
    required this.createdAt,
  });

  final String id;
  final String accountId;
  final String title;
  final String subtitle;
  final double amount;
  final String currency;
  final DateTime createdAt;

  String get createdAtLabel => DateHelper.formatDateTime(createdAt);
}

class MockBankCard {
  const MockBankCard({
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

  MockBankCard copyWith({bool? isFrozen, double? monthlyLimit}) {
    return MockBankCard(
      id: id,
      name: name,
      last4: last4,
      network: network,
      isFrozen: isFrozen ?? this.isFrozen,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      currency: currency,
    );
  }
}

class MockBankBiller {
  const MockBankBiller({required this.id, required this.name, required this.category});

  final String id;
  final String name;
  final String category;
}

class MockBankStore {
  MockBankStore() {
    _seed();
  }

  final _rng = Random(7);

  MockBankUser? _user;
  final Map<String, MockBankAccount> _accountsById = {};
  final List<MockBankTransaction> _transactions = [];
  final Map<String, MockBankCard> _cardsById = {};
  final List<MockBankBiller> _billers = [];

  bool get isAuthenticated => _user != null;
  MockBankUser? get currentUser => _user;

  Future<MockBankUser> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (email.trim().isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required.');
    }
    _user = MockBankUser(id: 'user_1', fullName: 'Alex Morgan', email: email.trim());
    return _user!;
  }

  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _user = null;
  }

  Future<List<MockBankAccount>> getAccounts() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    return _accountsById.values.toList(growable: false);
  }

  Future<List<MockBankTransaction>> getRecentTransactions({int limit = 12}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    return _transactions.take(limit).toList(growable: false);
  }

  Future<List<MockBankCard>> getCards() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    return _cardsById.values.toList(growable: false);
  }

  Future<MockBankCard> toggleCardFreeze(String cardId) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    final card = _cardsById[cardId];
    if (card == null) throw StateError('Card not found.');
    final updated = card.copyWith(isFrozen: !card.isFrozen);
    _cardsById[cardId] = updated;
    return updated;
  }

  Future<MockBankCard> updateCardMonthlyLimit(String cardId, double newLimit) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    if (newLimit <= 0) throw ArgumentError('Limit must be greater than 0.');
    final card = _cardsById[cardId];
    if (card == null) throw StateError('Card not found.');
    final updated = card.copyWith(monthlyLimit: newLimit);
    _cardsById[cardId] = updated;
    return updated;
  }

  Future<List<MockBankBiller>> getBillers() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _requireAuth();
    return List<MockBankBiller>.unmodifiable(_billers);
  }

  Future<void> payBill({
    required String billerId,
    required String fromAccountId,
    required double amount,
    String? reference,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    _requireAuth();
    if (amount <= 0) throw ArgumentError('Amount must be greater than 0.');

    final account = _accountsById[fromAccountId];
    if (account == null) throw StateError('Account not found.');
    if (account.balance < amount) throw StateError('Insufficient funds.');

    final biller = _billers.firstWhere(
      (b) => b.id == billerId,
      orElse: () => throw StateError('Biller not found.'),
    );

    _accountsById[fromAccountId] = account.copyWith(balance: account.balance - amount);

    final now = DateTime.now();
    final ref = (reference == null || reference.trim().isEmpty) ? 'Bill payment' : reference.trim();
    _transactions.insert(
      0,
      MockBankTransaction(
        id: 'bill_${now.microsecondsSinceEpoch}',
        accountId: fromAccountId,
        title: biller.name,
        subtitle: '${biller.category} • $ref',
        amount: -amount,
        currency: account.currency,
        createdAt: now,
      ),
    );
  }

  Future<void> transferBetweenOwnAccounts({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    String? note,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    _requireAuth();
    if (amount <= 0) throw ArgumentError('Amount must be greater than 0.');
    if (fromAccountId == toAccountId) throw ArgumentError('Choose different accounts.');

    final from = _accountsById[fromAccountId];
    final to = _accountsById[toAccountId];
    if (from == null || to == null) throw StateError('Account not found.');
    if (from.currency != to.currency) throw ArgumentError('Currency mismatch.');
    if (from.balance < amount) throw StateError('Insufficient funds.');

    _accountsById[fromAccountId] = from.copyWith(balance: from.balance - amount);
    _accountsById[toAccountId] = to.copyWith(balance: to.balance + amount);

    final now = DateTime.now();
    final memo = (note == null || note.trim().isEmpty) ? 'Transfer' : note.trim();

    _transactions.insert(
      0,
      MockBankTransaction(
        id: 'tx_${now.microsecondsSinceEpoch}_out',
        accountId: fromAccountId,
        title: memo,
        subtitle: 'To ${to.name}',
        amount: -amount,
        currency: from.currency,
        createdAt: now,
      ),
    );
    _transactions.insert(
      0,
      MockBankTransaction(
        id: 'tx_${now.microsecondsSinceEpoch}_in',
        accountId: toAccountId,
        title: memo,
        subtitle: 'From ${from.name}',
        amount: amount,
        currency: to.currency,
        createdAt: now,
      ),
    );
  }

  void _requireAuth() {
    if (!isAuthenticated) throw StateError('Not authenticated');
  }

  void _seed() {
    const currency = 'EUR';
    final checking = MockBankAccount(
      id: 'acc_checking',
      name: 'Everyday Checking',
      currency: currency,
      balance: 2840.42,
      ibanMasked: 'DE•• •••• •••• •••• 4829',
    );
    final savings = MockBankAccount(
      id: 'acc_savings',
      name: 'Savings Vault',
      currency: currency,
      balance: 12500.00,
      ibanMasked: 'DE•• •••• •••• •••• 9140',
    );
    _accountsById[checking.id] = checking;
    _accountsById[savings.id] = savings;

    final debitCard = MockBankCard(
      id: 'card_debit',
      name: 'Debit Card',
      last4: '4829',
      network: 'VISA',
      isFrozen: false,
      monthlyLimit: 2500,
      currency: currency,
    );
    final virtualCard = MockBankCard(
      id: 'card_virtual',
      name: 'Virtual Card',
      last4: '9140',
      network: 'Mastercard',
      isFrozen: true,
      monthlyLimit: 1200,
      currency: currency,
    );
    _cardsById[debitCard.id] = debitCard;
    _cardsById[virtualCard.id] = virtualCard;

    _billers.addAll(const [
      MockBankBiller(id: 'biller_power', name: 'City Power', category: 'Utilities'),
      MockBankBiller(id: 'biller_internet', name: 'FiberNet', category: 'Internet'),
      MockBankBiller(id: 'biller_mobile', name: 'MobilePlus', category: 'Mobile'),
      MockBankBiller(id: 'biller_insurance', name: 'SafeDrive', category: 'Insurance'),
    ]);

    final now = DateTime.now();
    for (var i = 0; i < 18; i++) {
      final isDebit = _rng.nextBool();
      final amt = (_rng.nextInt(8500) + 250) / 100.0;
      final accountId = (i % 3 == 0) ? savings.id : checking.id;
      _transactions.add(
        MockBankTransaction(
          id: 'seed_$i',
          accountId: accountId,
          title: _seedMerchant(i),
          subtitle: _seedCategory(i),
          amount: isDebit ? -amt : amt,
          currency: currency,
          createdAt: now.subtract(Duration(hours: i * 9)),
        ),
      );
    }
    _transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  String _seedMerchant(int i) {
    const merchants = [
      'Star Coffee',
      'Metro Transit',
      'Green Market',
      'Cloud Subscriptions',
      'Fuel Station',
      'Fresh Bakery',
      'Cinema City',
      'Mobile Top-up',
      'Gym Membership',
    ];
    return merchants[i % merchants.length];
  }

  String _seedCategory(int i) {
    const categories = [
      'Food & Drink',
      'Transport',
      'Groceries',
      'Subscriptions',
      'Auto',
      'Shopping',
      'Entertainment',
      'Utilities',
      'Health',
    ];
    return categories[i % categories.length];
  }
}

