import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_date_range.dart';
import '../models/transaction_filter.dart';
import '../models/transaction_summary.dart';
import '../models/transaction_type.dart';

abstract interface class TransactionRepository {
  // Implementations emit after a successful write.
  Stream<void> get changes;

  // Results use newest dates and highest IDs first and include both ends of the
  // date range. A non-negative limit caps the number of results.
  Future<List<Transaction>> fetchTransactions({
    TransactionFilter filter = const TransactionFilter(),
    int? limit,
  });

  Future<Transaction?> findTransaction(int id);

  Future<List<Category>> fetchCategories({TransactionType? type});

  // A missing range includes all transactions.
  Future<TransactionSummary> fetchSummary({TransactionDateRange? dateRange});

  Future<Transaction> addTransaction({
    required TransactionType type,
    required int amountInCents,
    required DateTime date,
    required int categoryId,
    String? description,
  });

  Future<void> updateTransaction(Transaction transaction);

  Future<void> deleteTransaction(int id);
}
