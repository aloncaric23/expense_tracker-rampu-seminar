import 'dart:async';

import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_date_range.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_summary.dart';
import '../models/transaction_type.dart';
import 'transaction_repository.dart';

final class DemoTransactionRepository implements TransactionRepository {
  DemoTransactionRepository() {
    final today = DateTime.now();
    _transactions.addAll([
      _sample(6, _groceries, 8640, today, 0),
      _sample(5, _salary, 237500, today, 1),
      _sample(4, _transport, 4260, today, 2),
      _sample(3, _housing, 68500, today, 3),
      _sample(2, _freelance, 32500, today, 4),
      _sample(1, _subscriptions, 1490, today, 5),
    ]);
  }

  static const _groceries = Category(
    id: 1,
    name: 'Namirnice',
    type: TransactionType.expense,
  );
  static const _salary = Category(
    id: 2,
    name: 'Plaća',
    type: TransactionType.income,
  );
  static const _transport = Category(
    id: 3,
    name: 'Prijevoz',
    type: TransactionType.expense,
  );
  static const _housing = Category(
    id: 4,
    name: 'Stanovanje',
    type: TransactionType.expense,
  );
  static const _freelance = Category(
    id: 5,
    name: 'Honorari',
    type: TransactionType.income,
  );
  static const _subscriptions = Category(
    id: 6,
    name: 'Pretplate',
    type: TransactionType.expense,
  );
  static const _categories = [
    _groceries,
    _salary,
    _transport,
    _housing,
    _freelance,
    _subscriptions,
  ];

  final _transactions = <Transaction>[];
  final _changes = StreamController<void>.broadcast();
  int _nextId = 7;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<Transaction>> fetchTransactions({
    TransactionFilter filter = const TransactionFilter(),
    int? limit,
  }) async {
    final matching = _transactions.where((transaction) {
      final categoryId = filter.categoryId;
      return (categoryId == null || transaction.categoryId == categoryId) &&
          _includesDate(filter.dateRange, transaction.date);
    }).toList();
    matching.sort((first, second) {
      final byDate = second.date.compareTo(first.date);
      return byDate == 0 ? second.id.compareTo(first.id) : byDate;
    });
    return List.unmodifiable(limit == null ? matching : matching.take(limit));
  }

  @override
  Future<Transaction?> findTransaction(int id) async {
    return _transactions
        .where((transaction) => transaction.id == id)
        .firstOrNull;
  }

  @override
  Future<List<Category>> fetchCategories({TransactionType? type}) async {
    return List.unmodifiable(
      _categories.where((category) => type == null || category.type == type),
    );
  }

  @override
  Future<TransactionSummary> fetchSummary({
    TransactionDateRange? dateRange,
  }) async {
    var income = 0;
    var expenses = 0;
    for (final transaction in _transactions) {
      if (!_includesDate(dateRange, transaction.date)) {
        continue;
      }
      switch (transaction.type) {
        case TransactionType.income:
          income += transaction.amountInCents;
        case TransactionType.expense:
          expenses += transaction.amountInCents;
      }
    }
    return TransactionSummary(incomeInCents: income, expensesInCents: expenses);
  }

  @override
  Future<Transaction> addTransaction({
    required TransactionType type,
    required int amountInCents,
    required DateTime date,
    required int categoryId,
    String? description,
  }) async {
    _requireCategory(categoryId, type);
    final transaction = Transaction(
      id: _nextId,
      type: type,
      amountInCents: amountInCents,
      date: date,
      categoryId: categoryId,
      description: description,
    );
    _nextId++;
    _transactions.add(transaction);
    _changes.add(null);
    return transaction;
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    _requireCategory(transaction.categoryId, transaction.type);
    final index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index == -1) throw Exception('Transaction no longer exists.');
    _transactions[index] = transaction;
    _changes.add(null);
  }

  @override
  Future<void> deleteTransaction(int id) async {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _transactions.removeAt(index);
    _changes.add(null);
  }

  Future<void> close() => _changes.close();

  static void _requireCategory(int categoryId, TransactionType type) {
    if (!_categories.any(
      (category) => category.id == categoryId && category.type == type,
    )) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'Invalid category for the transaction type',
      );
    }
  }

  static bool _includesDate(TransactionDateRange? range, DateTime date) =>
      range == null ||
      (!date.isBefore(range.start) && !date.isAfter(range.end));

  static Transaction _sample(
    int id,
    Category category,
    int cents,
    DateTime today,
    int daysAgo,
  ) {
    return Transaction(
      id: id,
      type: category.type,
      amountInCents: cents,
      date: DateTime(today.year, today.month, today.day - daysAgo),
      categoryId: category.id,
    );
  }
}
