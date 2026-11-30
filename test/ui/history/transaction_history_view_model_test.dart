import 'package:expense_tracker/data/models/transaction.dart';
import 'package:expense_tracker/data/models/transaction_date_range.dart';
import 'package:expense_tracker/data/models/transaction_filter.dart';
import 'package:expense_tracker/ui/history/transaction_history_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  test(
    'sorts all transactions newest first and uses the ID to break date ties',
    () async {
      final repository = FakeTransactionRepository();
      final viewModel = TransactionHistoryViewModel(repository);
      addTearDown(repository.close);
      addTearDown(viewModel.dispose);
      repository.transactions = [
        for (final (id, day) in [
          (1, 5),
          (2, 1),
          (3, 5),
          (4, 4),
          (5, 3),
          (6, 2),
        ])
          Transaction(
            id: id,
            type: testExpenseCategory.type,
            amountInCents: 150,
            date: DateTime(2026, 1, day),
            categoryId: testExpenseCategory.id,
            description: id == 3 ? 'Večera' : null,
          ),
      ];

      viewModel.loadTransactions();
      final entries = (await viewModel.entries)!;

      expect(entries.map((entry) => entry.transaction.id), [3, 1, 4, 5, 6, 2]);
      expect(entries.first.title, 'Večera');
      expect(entries[1].title, testExpenseCategory.name);
      expect(entries.first.amountLabel, '−1,50 €');
    },
  );

  test(
    'forwards the combined filter, keeps it on reload and clears it on request',
    () async {
      final repository = FakeTransactionRepository();
      final viewModel = TransactionHistoryViewModel(repository);
      addTearDown(repository.close);
      addTearDown(viewModel.dispose);
      final filter = TransactionFilter(
        categoryId: testExpenseCategory.id,
        dateRange: TransactionDateRange(
          start: DateTime(2024, 2, 29),
          end: DateTime(2024, 2, 29),
        ),
      );

      viewModel.loadTransactions(filter: filter);
      expect(viewModel.filter, same(filter));
      expect(await viewModel.transactions, isEmpty);
      viewModel.loadTransactions();
      viewModel.loadTransactions(filter: const TransactionFilter());

      expect(repository.historyRequests, [
        same(filter),
        same(filter),
        isA<TransactionFilter>()
            .having((value) => value.categoryId, 'category', isNull)
            .having((value) => value.dateRange, 'date range', isNull),
      ]);
    },
  );
}
