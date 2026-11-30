import 'dart:async';

import 'package:expense_tracker/data/models/transaction.dart';
import 'package:expense_tracker/data/models/transaction_summary.dart';
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/data/repositories/demo_transaction_repository.dart';
import 'package:expense_tracker/ui/core/finance_format.dart';
import 'package:expense_tracker/ui/overview/overview_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;

  setUp(() => repository = FakeTransactionRepository());
  tearDown(() => repository.close());

  test('uses the total across all records and shows at most five in repository order', () async {
    repository.transactions = [
      for (var id = 6; id > 0; id--)
        Transaction(
          id: id,
          type: TransactionType.expense,
          amountInCents: 1,
          date: DateTime(2024, 2, id),
          categoryId: id == 5 ? 99 : testExpenseCategory.id,
        ),
    ];
    repository.summary = const TransactionSummary(
      incomeInCents: 0,
      expensesInCents: 6,
    );
    final viewModel = OverviewViewModel(repository);
    addTearDown(viewModel.dispose);

    final overview = await viewModel.overview;

    expect(repository.summaryRequests.single, isNull);
    expect(overview.summary.balanceInCents, -6);
    expect(overview.recent.map((entry) => entry.transaction.id), [
      6,
      5,
      4,
      3,
      2,
    ]);
    expect(overview.recent.first.categoryName, 'Namirnice');
    expect(overview.recent[1].categoryName, 'Bez kategorije');
  });

  test(
    'shows zero for an empty ledger and refreshes when the repository changes',
    () async {
      final viewModel = OverviewViewModel(repository);
      addTearDown(viewModel.dispose);
      final initial = await viewModel.overview;
      expect(initial.summary.incomeInCents, 0);
      expect(initial.summary.expensesInCents, 0);
      expect(initial.summary.balanceInCents, 0);
      expect(initial.recent, isEmpty);

      final updated = Completer<void>();
      viewModel.addListener(updated.complete);
      repository.summary = const TransactionSummary(
        incomeInCents: 123,
        expensesInCents: 0,
      );
      repository.transactions = [
        Transaction(
          id: 1,
          type: TransactionType.income,
          amountInCents: 123,
          date: DateTime(2024, 2, 29),
          categoryId: testIncomeCategory.id,
        ),
      ];
      repository.publishChange();

      await updated.future;
      final overview = await viewModel.overview;
      expect(overview.summary.balanceInCents, 123);
      expect(overview.recent.single.transaction.id, 1);
    },
  );

  test(
    'sums exact cents across all transactions after add, edit and delete',
    () async {
      final demo = DemoTransactionRepository();
      addTearDown(demo.close);
      final viewModel = OverviewViewModel(demo);
      addTearDown(viewModel.dispose);
      final initial = (await viewModel.overview).summary;
      expect(initial.incomeInCents, 270000);
      expect(initial.expensesInCents, 82890);
      final latestDate = (await demo.fetchTransactions()).first.date;

      final afterAdd = demo.changes.first;
      final income = await demo.addTransaction(
        type: TransactionType.income,
        amountInCents: 11,
        date: latestDate,
        categoryId: testIncomeCategory.id,
      );
      await afterAdd;
      var overview = await viewModel.overview;
      expect(overview.summary.incomeInCents, 270011);
      expect(overview.summary.expensesInCents, 82890);
      expect(overview.summary.balanceInCents, 187121);
      expect(overview.recent.first.transaction.id, income.id);
      expect(overview.recent, hasLength(5));

      final afterEdit = demo.changes.first;
      await demo.updateTransaction(
        Transaction(
          id: income.id,
          type: TransactionType.expense,
          amountInCents: 23,
          date: latestDate,
          categoryId: testExpenseCategory.id,
        ),
      );
      await afterEdit;
      overview = await viewModel.overview;
      expect(overview.summary.incomeInCents, 270000);
      expect(overview.summary.expensesInCents, 82913);
      expect(overview.summary.balanceInCents, 187087);
      expect(overview.recent.first.transaction.type, TransactionType.expense);

      final afterDelete = demo.changes.first;
      await demo.deleteTransaction(income.id);
      await afterDelete;
      overview = await viewModel.overview;
      expect(overview.summary.incomeInCents, 270000);
      expect(overview.summary.expensesInCents, 82890);
      expect(overview.summary.balanceInCents, 187110);
      expect(overview.recent.map((entry) => entry.transaction.id), [
        6,
        5,
        4,
        3,
        2,
      ]);
    },
  );

  test('formats euro values with two exact decimal digits', () {
    expect(formatEuroAmount(0), '0,00 €');
    expect(formatEuroAmount(1), '0,01 €');
    expect(formatEuroAmount(-1), '−0,01 €');
    expect(formatEuroAmount(123456), '1.234,56 €');
  });
}
