import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_summary.dart';
import '../../data/repositories/transaction_repository.dart';

class OverviewViewModel extends ChangeNotifier {
  OverviewViewModel(this._repository) {
    _overview = _fetchOverview();
    _changes = _repository.changes.listen((_) => reload());
  }

  final TransactionRepository _repository;
  late final StreamSubscription<void> _changes;
  late Future<OverviewData> _overview;

  Future<OverviewData> get overview => _overview;

  void reload() {
    _overview = _fetchOverview();
    notifyListeners();
  }

  Future<OverviewData> _fetchOverview() async {
    final summary = await _repository.fetchSummary();
    final recent = await _repository.fetchTransactions();
    final categories = await _repository.fetchCategories();
    final categoryNames = {
      for (final category in categories) category.id: category.name,
    };
    return OverviewData(
      summary: summary,
      categories: List.unmodifiable(categories),
      recent: List.unmodifiable(
        recent
            .take(5)
            .map(
              (transaction) => OverviewTransaction(
                transaction: transaction,
                categoryName:
                    categoryNames[transaction.categoryId] ?? 'Bez kategorije',
              ),
            ),
      ),
    );
  }

  bool isValidAmount(String input) => _parseAmount(input) != null;

  Future<void> addTransaction({
    required Category category,
    required String amount,
  }) async {
    final amountInCents = _parseAmount(amount);
    if (amountInCents == null) {
      throw ArgumentError.value(amount, 'amount', 'Invalid euro amount');
    }
    await _repository.addTransaction(
      type: category.type,
      amountInCents: amountInCents,
      date: DateTime.now(),
      categoryId: category.id,
    );
  }

  int? _parseAmount(String input) {
    final match = RegExp(r'^([0-9]{1,9})(?:[,.]([0-9]{1,2}))?$')
        .firstMatch(input.trim());
    if (match == null) return null;

    final euros = int.parse(match.group(1)!);
    final cents = int.parse((match.group(2) ?? '').padRight(2, '0'));
    final total = euros * 100 + cents;
    return total > 0 ? total : null;
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}

final class OverviewData {
  const OverviewData({
    required this.summary,
    required this.categories,
    required this.recent,
  });

  final TransactionSummary summary;
  final List<Category> categories;
  final List<OverviewTransaction> recent;
}

final class OverviewTransaction {
  const OverviewTransaction({
    required this.transaction,
    required this.categoryName,
  });

  final Transaction transaction;
  final String categoryName;
}
