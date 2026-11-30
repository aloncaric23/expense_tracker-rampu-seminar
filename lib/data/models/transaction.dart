import 'transaction_type.dart';

final class Transaction {
  Transaction({
    required this.id,
    required this.type,
    required this.amountInCents,
    required DateTime date,
    required this.categoryId,
  }) : date = DateTime(date.year, date.month, date.day) {
    if (amountInCents <= 0) {
      throw ArgumentError.value(
        amountInCents,
        'amountInCents',
        'Must be positive',
      );
    }
  }

  final int id;
  final TransactionType type;
  final int amountInCents;
  final DateTime date;
  final int categoryId;
}
