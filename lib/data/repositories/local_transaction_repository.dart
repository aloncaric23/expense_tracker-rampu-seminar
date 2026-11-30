import 'dart:async';

import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_date_range.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_summary.dart';
import '../models/transaction_type.dart';
import '../services/expense_database_service.dart';
import 'transaction_repository.dart';

final class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository(this._service);

  final ExpenseDatabaseService _service;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<Category>> fetchCategories({TransactionType? type}) async {
    final rows = await _service.fetchCategories(type: type?.name);
    return List.unmodifiable(
      rows.map((row) {
        return Category(
          id: row['id'] as int,
          name: row['name'] as String,
          type: TransactionType.values.byName(row['type'] as String),
        );
      }),
    );
  }

  @override
  Future<List<Transaction>> fetchTransactions({
    TransactionFilter filter = const TransactionFilter(),
    int? limit,
  }) async {
    if (limit != null) RangeError.checkNotNegative(limit, 'limit');
    final range = filter.dateRange;
    final rows = await _service.fetchTransactions(
      categoryId: filter.categoryId,
      start: range == null ? null : _encodeDate(range.start),
      end: range == null ? null : _encodeDate(range.end),
      limit: limit,
    );
    return List.unmodifiable(rows.map(_readTransaction));
  }

  @override
  Future<Transaction?> findTransaction(int id) async {
    final row = await _service.findTransaction(id);
    return row == null ? null : _readTransaction(row);
  }

  @override
  Future<TransactionSummary> fetchSummary({
    TransactionDateRange? dateRange,
  }) async {
    final rows = await _service.fetchSummary(
      start: dateRange == null ? null : _encodeDate(dateRange.start),
      end: dateRange == null ? null : _encodeDate(dateRange.end),
    );
    final totals = {
      for (final row in rows) row['type'] as String: row['total'] as int,
    };
    return TransactionSummary(
      incomeInCents: totals[TransactionType.income.name] ?? 0,
      expensesInCents: totals[TransactionType.expense.name] ?? 0,
    );
  }

  @override
  Future<Transaction> addTransaction({
    required TransactionType type,
    required int amountInCents,
    required DateTime date,
    required int categoryId,
    String? description,
  }) async {
    final values = _writeValues(
      type: type,
      cents: amountInCents,
      date: date,
      categoryId: categoryId,
      description: description,
    );
    final id = await _service.insertTransaction(values);
    final transaction = Transaction(
      id: id,
      type: type,
      amountInCents: amountInCents,
      date: date,
      categoryId: categoryId,
      description: description,
    );
    _publishChange();
    return transaction;
  }

  @override
  Future<void> updateTransaction(Transaction transaction) async {
    final updated = await _service.updateTransaction(
      transaction.id,
      _writeValues(
        type: transaction.type,
        cents: transaction.amountInCents,
        date: transaction.date,
        categoryId: transaction.categoryId,
        description: transaction.description,
      ),
    );
    if (updated == 0) throw Exception('Transaction no longer exists.');
    _publishChange();
  }

  @override
  Future<void> deleteTransaction(int id) async {
    if (await _service.deleteTransaction(id) > 0) _publishChange();
  }

  void _publishChange() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> close() async {
    await _changes.close();
    await _service.close();
  }

  static Transaction _readTransaction(Map<String, Object?> row) {
    return Transaction(
      id: row['id'] as int,
      type: TransactionType.values.byName(row['type'] as String),
      amountInCents: row['amount_cents'] as int,
      date: DateTime.parse(row['date'] as String),
      categoryId: row['category_id'] as int,
      description: row['description'] as String?,
    );
  }

  static Map<String, Object?> _writeValues({
    required TransactionType type,
    required int cents,
    required DateTime date,
    required int categoryId,
    String? description,
  }) {
    final note = description?.trim();
    return {
      'type': type.name,
      'amount_cents': cents,
      'date': _encodeDate(date),
      'category_id': categoryId,
      'description': note == null || note.isEmpty ? null : note,
    };
  }

  static String _encodeDate(DateTime date) {
    if (date.year < 1 || date.year > 9999) {
      throw ArgumentError.value(
        date,
        'date',
        'Year must be between 1 and 9999',
      );
    }
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
