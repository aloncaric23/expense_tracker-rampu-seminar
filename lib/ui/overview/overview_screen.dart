import 'package:material_ui/material_ui.dart';

import 'overview_view_model.dart';
import 'widgets/add_transaction_dialog.dart';
import 'widgets/balance_card.dart';
import 'widgets/recent_transactions.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({
    required this.title,
    required this.viewModel,
    super.key,
  });

  final String title;
  final OverviewViewModel viewModel;

  Future<void> _openAddDialog(BuildContext context, OverviewData data) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddTransactionDialog(
        viewModel: viewModel,
        categories: data.categories,
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transakcija je dodana.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => FutureBuilder<OverviewData>(
        future: viewModel.overview,
        builder: (context, snapshot) {
          final data = snapshot.connectionState == ConnectionState.done
              ? snapshot.data
              : null;
          return Scaffold(
            appBar: AppBar(title: Text(title), centerTitle: false),
            body: SafeArea(
              top: false,
              child: switch (snapshot.connectionState) {
                ConnectionState.done when snapshot.hasError => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Pregled nije moguće učitati.'),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: viewModel.reload,
                          child: const Text('Pokušaj ponovno'),
                        ),
                      ],
                    ),
                  ),
                ),
                ConnectionState.done when data != null => _OverviewContent(
                  data: data,
                ),
                _ => const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Učitavanje pregleda',
                  ),
                ),
              },
            ),
            floatingActionButton: data == null || data.categories.isEmpty
                ? null
                : FloatingActionButton.extended(
                    onPressed: () => _openAddDialog(context, data),
                    icon: const Icon(Icons.add),
                    label: const Text('Dodaj transakciju'),
                  ),
          );
        },
      ),
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({required this.data});

  final OverviewData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balance = BalanceCard(summary: data.summary);
    final transactions = RecentTransactions(transactions: data.recent);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Pregled',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 720) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        balance,
                        const SizedBox(height: 28),
                        transactions,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: balance),
                      const SizedBox(width: 28),
                      Expanded(flex: 3, child: transactions),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
