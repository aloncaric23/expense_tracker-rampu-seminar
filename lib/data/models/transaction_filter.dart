import 'transaction_date_range.dart';

final class TransactionFilter {
  const TransactionFilter({this.categoryId, this.dateRange});

  final int? categoryId;
  final TransactionDateRange? dateRange;
}
