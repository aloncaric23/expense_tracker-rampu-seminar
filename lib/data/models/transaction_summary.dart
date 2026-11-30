final class TransactionSummary {
  const TransactionSummary({
    required this.incomeInCents,
    required this.expensesInCents,
  }) : balanceInCents = incomeInCents - expensesInCents;

  final int incomeInCents;
  final int expensesInCents;

  final int balanceInCents;
}
