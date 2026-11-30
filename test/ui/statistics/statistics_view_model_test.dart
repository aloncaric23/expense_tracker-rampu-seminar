import 'package:expense_tracker/data/models/transaction.dart';
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/ui/statistics/statistics_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  test(
    'sums cents and calculates each category share within the selected month',
    () async {
      final repository = FakeTransactionRepository()
        ..transactions = [
          _transaction(1, DateTime(2024, 2), 3301, expense: false),
          _transaction(2, DateTime(2024, 2, 20), 125),
          _transaction(3, DateTime(2024, 2, 29), 100),
          _transaction(4, DateTime(2024, 2, 29), 75, categoryId: 99),
          _transaction(5, DateTime(2024, 3), 200),
        ];
      final model = StatisticsViewModel(
        repository,
        now: () => DateTime(2024, 2, 12),
      );
      addTearDown(repository.close);
      addTearDown(model.dispose);

      final statistics = await model.statistics;
      expect(statistics.range.start, DateTime(2024, 2));
      expect(statistics.range.end, DateTime(2024, 2, 29));
      expect(statistics.summary.incomeInCents, 3301);
      expect(statistics.summary.expensesInCents, 300);
      expect(statistics.months.single.month, DateTime(2024, 2));
      expect(statistics.months.single.incomeInCents, 3301);
      expect(statistics.months.single.expensesInCents, 300);
      expect(statistics.monthlyPeakInCents, 3301);
      expect(statistics.categories.map((category) => category.name), [
        testExpenseCategory.name,
        'Kategorija 99',
      ]);
      expect(statistics.categories.map((category) => category.amountInCents), [
        225,
        75,
      ]);
      expect(statistics.categories.map((category) => category.share), [
        0.75,
        0.25,
      ]);
    },
  );

  test(
    'handles a previous month in another year and orders all 12 yearly buckets',
    () async {
      final repository = FakeTransactionRepository()
        ..transactions = [
          _transaction(1, DateTime(2023, 12, 31), 10),
          _transaction(2, DateTime(2024), 20, expense: false),
          _transaction(3, DateTime(2024, 3), 40),
          _transaction(4, DateTime(2024, 12, 31), 15, expense: false),
          _transaction(5, DateTime(2025), 99),
        ];
      final model = StatisticsViewModel(
        repository,
        now: () => DateTime(2024, 1, 8),
      );
      addTearDown(repository.close);
      addTearDown(model.dispose);

      final january = await model.statistics;
      expect(january.categories, isEmpty);
      expect(january.months.single.incomeInCents, 20);
      expect(january.summary.expensesInCents, 0);

      model.selectPeriod(StatisticsPeriod.previousMonth);
      final december = await model.statistics;
      expect(december.range.start, DateTime(2023, 12));
      expect(december.range.end, DateTime(2023, 12, 31));
      expect(december.summary.expensesInCents, 10);
      expect(december.categories.single.share, 1);

      model.selectPeriod(StatisticsPeriod.currentYear);
      final year = await model.statistics;
      expect(year.range.end, DateTime(2024, 12, 31));
      expect(year.summary.incomeInCents, 35);
      expect(year.summary.expensesInCents, 40);
      expect(
        year.months.map((month) => month.month.month),
        List.generate(12, (i) => i + 1),
      );
      expect(year.months.map((month) => month.incomeInCents), [
        20,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        15,
      ]);
      expect(year.months.map((month) => month.expensesInCents), [
        0,
        0,
        40,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ]);
      expect(year.monthlyPeakInCents, 40);
    },
  );

  test('refreshes the selected period when repository data changes', () async {
    final repository = FakeTransactionRepository();
    final model = StatisticsViewModel(
      repository,
      now: () => DateTime(2024, 2, 12),
    );
    addTearDown(repository.close);
    addTearDown(model.dispose);
    final empty = await model.statistics;
    expect(empty.monthlyPeakInCents, 0);
    expect(empty.categories, isEmpty);
    expect(empty.summary.incomeInCents, 0);
    expect(empty.summary.expensesInCents, 0);

    model.selectPeriod(StatisticsPeriod.previousMonth);
    await model.statistics;
    repository.transactions = [_transaction(1, DateTime(2024, 1, 31), 1)];
    final change = repository.changes.first;
    repository.publishChange();
    await change;

    final refreshed = await model.statistics;
    expect(model.period, StatisticsPeriod.previousMonth);
    expect(refreshed.summary.expensesInCents, 1);
  });
}

Transaction _transaction(
  int id,
  DateTime date,
  int amount, {
  bool expense = true,
  int? categoryId,
}) {
  final category = expense ? testExpenseCategory : testIncomeCategory;
  return Transaction(
    id: id,
    type: expense ? TransactionType.expense : TransactionType.income,
    amountInCents: amount,
    date: date,
    categoryId: categoryId ?? category.id,
  );
}
