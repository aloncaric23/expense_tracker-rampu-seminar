import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction_type.dart';
import '../../data/repositories/transaction_repository.dart';
import '../core/finance_format.dart';

class TransactionHistoryViewModel extends ChangeNotifier {
  TransactionHistoryViewModel(this._repository) {
    _changes = _repository.changes.listen((_) => loadTransactions());
  }

  final TransactionRepository _repository;
  late final StreamSubscription<void> _changes;
  TransactionFilter _filter = const TransactionFilter();
  Future<List<TransactionListEntry>>? _entries;

  TransactionFilter get filter => _filter;
  Future<List<TransactionListEntry>>? get entries => _entries;
  Future<List<Transaction>>? get transactions => _entries?.then(
    (entries) => List.unmodifiable(entries.map((entry) => entry.transaction)),
  );

  void loadTransactions({TransactionFilter? filter}) {
    _filter = filter ?? _filter;
    _entries = _fetchEntries(_filter);
    notifyListeners();
  }

  Future<List<TransactionListEntry>> _fetchEntries(
    TransactionFilter filter,
  ) async {
    final transactions =
        (await _repository.fetchTransactions(filter: filter)).toList()
          ..sort((first, second) {
            final byDate = second.date.compareTo(first.date);
            return byDate == 0 ? second.id.compareTo(first.id) : byDate;
          });
    if (transactions.isEmpty) return const [];

    final categories = await _repository.fetchCategories();
    final names = {
      for (final category in categories) category.id: category.name,
    };
    return List.unmodifiable(
      transactions.map(
        (transaction) => TransactionListEntry(
          transaction: transaction,
          categoryName: names[transaction.categoryId] ?? 'Bez kategorije',
        ),
      ),
    );
  }

  Future<void> deleteTransaction(int id) => _repository.deleteTransaction(id);

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}

final class TransactionListEntry {
  const TransactionListEntry({
    required this.transaction,
    required this.categoryName,
  });

  final Transaction transaction;
  final String categoryName;

  String get title => transaction.description ?? categoryName;
  bool get isIncome => transaction.type == TransactionType.income;
  String get typeLabel => isIncome ? 'Prihod' : 'Rashod';
  String get dateLabel => formatTransactionDate(transaction.date);
  String get amountLabel => isIncome
      ? '+${formatEuroAmount(transaction.amountInCents)}'
      : formatEuroAmount(-transaction.amountInCents);
}
