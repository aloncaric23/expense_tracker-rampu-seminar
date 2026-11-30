import 'package:expense_tracker/data/models/transaction_date_range.dart';
import 'package:expense_tracker/data/models/transaction_summary.dart';
import 'package:expense_tracker/ui/statistics/statistics_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  test(
    'queries the initial and selected ranges and exposes the returned totals',
    () async {
      final repository = FakeTransactionRepository();
      addTearDown(repository.close);
      final february = TransactionDateRange(
        start: DateTime(2024, 2, 1),
        end: DateTime(2024, 2, 29),
      );
      final leapDay = TransactionDateRange(
        start: DateTime(2024, 2, 29),
        end: DateTime(2024, 2, 29),
      );
      final viewModel = StatisticsViewModel(repository, initialRange: february);
      addTearDown(viewModel.dispose);

      viewModel.loadSummary();
      expect((await viewModel.summary)?.balanceInCents, 0);
      repository.summary = const TransactionSummary(
        incomeInCents: 240,
        expensesInCents: 241,
      );
      viewModel.loadSummary(dateRange: leapDay);
      expect(viewModel.dateRange, same(leapDay));
      expect((await viewModel.summary)?.balanceInCents, -1);
      expect(repository.summaryRequests, [same(february), same(leapDay)]);
    },
  );
}
