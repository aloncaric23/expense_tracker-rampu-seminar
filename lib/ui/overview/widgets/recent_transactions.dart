import 'package:material_ui/material_ui.dart';

import '../../../data/models/transaction_type.dart';
import '../../core/finance_format.dart';
import '../overview_view_model.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({
    required this.transactions,
    required this.onViewAll,
    required this.onOpenDetails,
    super.key,
  });

  final List<OverviewTransaction> transactions;
  final VoidCallback onViewAll;
  final ValueChanged<OverviewTransaction> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Posljednje transakcije',
                style: theme.textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              child: const Text('Sve transakcije'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Još nema transakcija.'),
          )
        else
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            color: theme.colorScheme.surfaceContainerLow,
            child: Column(
              children: [
                for (var index = 0; index < transactions.length; index++) ...[
                  if (index > 0)
                    const Divider(height: 1, indent: 64, endIndent: 16),
                  TransactionTile(
                    entry: transactions[index],
                    onTap: () => onOpenDetails(transactions[index]),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({required this.entry, required this.onTap, super.key});

  final OverviewTransaction entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final transaction = entry.transaction;
    final isIncome = transaction.type == TransactionType.income;
    final label = isIncome ? 'Prihod' : 'Rashod';
    final amount = isIncome
        ? '+${formatEuroAmount(transaction.amountInCents)}'
        : formatEuroAmount(-transaction.amountInCents);
    final date = formatTransactionDate(transaction.date);

    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isIncome
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest,
                foregroundColor: isIncome
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant,
                child: Icon(
                  isIncome
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final description = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.categoryName,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          '$label · $date',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );
                    final amountText = Text(
                      amount,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    );
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(14) > 20;
                    if (constraints.maxWidth < 200 || largeText) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          description,
                          const SizedBox(height: 4),
                          amountText,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: description),
                        const SizedBox(width: 12),
                        Flexible(child: amountText),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
