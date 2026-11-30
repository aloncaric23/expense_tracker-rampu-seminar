final class TransactionSummary {
  const TransactionSummary({
    required this.incomeInCents,
    required this.expensesInCents,
  });

  final int incomeInCents;
  final int expensesInCents;

  int get balanceInCents => incomeInCents - expensesInCents;
}
