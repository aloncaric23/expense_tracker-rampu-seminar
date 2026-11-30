import 'package:material_ui/material_ui.dart';

import '../../../data/models/transaction_summary.dart';
import '../../core/finance_format.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({required this.summary, super.key});

  final TransactionSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final balance = summary.balanceInCents;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.onPrimaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              balance < 0 ? 'Negativan saldo' : 'Ukupni saldo',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.primaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              formatEuroAmount(balance),
              style: theme.textTheme.headlineLarge?.copyWith(
                color: colors.primaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Divider(
                color: colors.primaryContainer.withValues(alpha: 0.30),
              ),
            ),
            Wrap(
              spacing: 32,
              runSpacing: 16,
              children: [
                _BalanceMetric(
                  label: 'Ukupni prihodi',
                  amount: summary.incomeInCents,
                  icon: Icons.south_west_rounded,
                ),
                _BalanceMetric(
                  label: 'Ukupni rashodi',
                  amount: summary.expensesInCents,
                  icon: Icons.north_east_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({
    required this.label,
    required this.amount,
    required this.icon,
  });

  final String label;
  final int amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.primaryContainer;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: foreground, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: foreground),
              ),
              Text(
                formatEuroAmount(amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
