import 'package:expense_tracker/data/models/transaction_date_range.dart';
import 'package:expense_tracker/data/models/transaction_filter.dart';
import 'package:expense_tracker/ui/history/transaction_history_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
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
