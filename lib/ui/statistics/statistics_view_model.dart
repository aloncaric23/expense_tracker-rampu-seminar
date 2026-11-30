import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/models/transaction_date_range.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction_summary.dart';
import '../../data/models/transaction_type.dart';
import '../../data/repositories/transaction_repository.dart';

enum StatisticsPeriod { currentMonth, previousMonth, currentYear }

class StatisticsViewModel extends ChangeNotifier {
  StatisticsViewModel(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _statistics = _loadStatistics();
    _changes = _repository.changes.listen((_) => reload());
  }

  final TransactionRepository _repository;
  final DateTime Function() _now;
  late final StreamSubscription<void> _changes;
  late Future<StatisticsData> _statistics;
  StatisticsPeriod _period = StatisticsPeriod.currentMonth;

  StatisticsPeriod get period => _period;
  Future<StatisticsData> get statistics => _statistics;

  void selectPeriod(StatisticsPeriod period) {
    if (_period == period) return;
    _period = period;
    reload();
  }

  void reload() {
    _statistics = _loadStatistics();
    notifyListeners();
  }

  Future<StatisticsData> _loadStatistics() async {
    final today = _now();
    final firstMonth = switch (_period) {
      StatisticsPeriod.currentMonth => DateTime(today.year, today.month),
      StatisticsPeriod.previousMonth => DateTime(today.year, today.month - 1),
      StatisticsPeriod.currentYear => DateTime(today.year),
    };
    final monthCount = _period == StatisticsPeriod.currentYear ? 12 : 1;
    final range = TransactionDateRange(
      start: firstMonth,
      end: DateTime(firstMonth.year, firstMonth.month + monthCount, 0),
    );
    final transactions = await _repository.fetchTransactions(
      filter: TransactionFilter(dateRange: range),
    );
    final incomes = List.filled(monthCount, 0);
    final expenses = List.filled(monthCount, 0);
    final categoryTotals = <int, int>{};
    var incomeTotal = 0;
    var expenseTotal = 0;

    for (final transaction in transactions) {
      final index = transaction.date.month - firstMonth.month;
      final amount = transaction.amountInCents;
      switch (transaction.type) {
        case TransactionType.income:
          incomeTotal += amount;
          incomes[index] += amount;
        case TransactionType.expense:
          expenseTotal += amount;
          expenses[index] += amount;
          categoryTotals.update(
            transaction.categoryId,
            (total) => total + amount,
            ifAbsent: () => amount,
          );
      }
    }

    final categories = categoryTotals.isEmpty
        ? const <int, String>{}
        : {
            for (final category in await _repository.fetchCategories(
              type: TransactionType.expense,
            ))
              category.id: category.name,
          };
    final spending =
        [
          for (final entry in categoryTotals.entries)
            CategorySpending(
              categoryId: entry.key,
              name: categories[entry.key] ?? 'Kategorija ${entry.key}',
              amountInCents: entry.value,
              share: entry.value / expenseTotal,
            ),
        ]..sort((a, b) {
          final byAmount = b.amountInCents.compareTo(a.amountInCents);
          return byAmount == 0
              ? a.categoryId.compareTo(b.categoryId)
              : byAmount;
        });

    return StatisticsData(
      range: range,
      summary: TransactionSummary(
        incomeInCents: incomeTotal,
        expensesInCents: expenseTotal,
      ),
      categories: List.unmodifiable(spending),
      months: List.unmodifiable([
        for (var index = 0; index < monthCount; index++)
          MonthlyTotals(
            month: DateTime(firstMonth.year, firstMonth.month + index),
            incomeInCents: incomes[index],
            expensesInCents: expenses[index],
          ),
      ]),
      monthlyPeakInCents: math.max(
        incomes.reduce(math.max),
        expenses.reduce(math.max),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}

final class StatisticsData {
  const StatisticsData({
    required this.range,
    required this.summary,
    required this.categories,
    required this.months,
    required this.monthlyPeakInCents,
  });

  final TransactionDateRange range;
  final TransactionSummary summary;
  final List<CategorySpending> categories;
  final List<MonthlyTotals> months;
  final int monthlyPeakInCents;
}

final class CategorySpending {
  const CategorySpending({
    required this.categoryId,
    required this.name,
    required this.amountInCents,
    required this.share,
  });

  final int categoryId;
  final String name;
  final int amountInCents;
  final double share;
}

final class MonthlyTotals {
  const MonthlyTotals({
    required this.month,
    required this.incomeInCents,
    required this.expensesInCents,
  });

  final DateTime month;
  final int incomeInCents;
  final int expensesInCents;
}
