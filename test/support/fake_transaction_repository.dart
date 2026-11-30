import 'dart:async';

import 'package:expense_tracker/data/models/category.dart';
import 'package:expense_tracker/data/models/transaction.dart';
import 'package:expense_tracker/data/models/transaction_date_range.dart';
import 'package:expense_tracker/data/models/transaction_filter.dart';
import 'package:expense_tracker/data/models/transaction_summary.dart';
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/data/repositories/transaction_repository.dart';

const testExpenseCategory = Category(
  id: 1,
  name: 'Namirnice',
  type: TransactionType.expense,
);
const testIncomeCategory = Category(
  id: 2,
  name: 'Plaća',
  type: TransactionType.income,
);

class FakeTransactionRepository implements TransactionRepository {
  List<Transaction> transactions = [];
  TransactionSummary summary = const TransactionSummary(
    incomeInCents: 0,
    expensesInCents: 0,
  );
  Future<List<Category>> Function()? categoryLoader;
  Future<void> Function()? beforeWrite;

  final writeAttempts = <Transaction>[];
  final savedTransactions = <Transaction>[];
  final historyRequests = <TransactionFilter>[];
  final summaryRequests = <TransactionDateRange?>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void publishChange() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Future<List<Category>> fetchCategories({TransactionType? type}) async {
    final load = categoryLoader;
    if (load != null) return load();
    return [
      if (type == null || type == TransactionType.expense) testExpenseCategory,
      if (type == null || type == TransactionType.income) testIncomeCategory,
    ];
  }

  @override
  Future<List<Transaction>> fetchTransactions({
    TransactionFilter filter = const TransactionFilter(),
    int? limit,
  }) async {
    historyRequests.add(filter);
    final range = filter.dateRange;
    final matching = transactions.where(
      (item) =>
          (filter.categoryId == null || item.categoryId == filter.categoryId) &&
          (range == null ||
              (!item.date.isBefore(range.start) &&
                  !item.date.isAfter(range.end))),
    );
    return (limit == null ? matching : matching.take(limit)).toList();
  }

  @override
  Future<TransactionSummary> fetchSummary({
    TransactionDateRange? dateRange,
  }) async {
    summaryRequests.add(dateRange);
    return summary;
  }

  @override
  Future<Transaction> addTransaction({
    required TransactionType type,
    required int amountInCents,
    required DateTime date,
    required int categoryId,
    String? description,
  }) async {
    final transaction = Transaction(
      id: writeAttempts.length + 1,
      type: type,
      amountInCents: amountInCents,
      date: date,
      categoryId: categoryId,
      description: description,
    );
    writeAttempts.add(transaction);
    final write = beforeWrite;
    if (write != null) await write();
    savedTransactions.add(transaction);
    publishChange();
    return transaction;
  }

  @override
  Future<Transaction?> findTransaction(int id) async {
    throw UnsupportedError('Finding a transaction is outside this fake.');
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    throw UnsupportedError('Updating a transaction is outside this fake.');
  }

  @override
  Future<void> deleteTransaction(int id) async {
    throw UnsupportedError('Deleting a transaction is outside this fake.');
  }
}
