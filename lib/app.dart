import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/repositories/local_transaction_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/expense_database_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/overview/overview_screen.dart';
import 'ui/overview/overview_view_model.dart';
import 'ui/transaction_form/transaction_form_screen.dart';
import 'ui/transaction_form/transaction_form_view_model.dart';

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({this.repository, super.key});

  static const appName = 'ExpenseTracker';
  final TransactionRepository? repository;

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  LocalTransactionRepository? _localRepository;
  late final TransactionRepository _repository;
  late final OverviewViewModel _overview;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        (_localRepository = LocalTransactionRepository(
          ExpenseDatabaseService(),
        ));
    _overview = OverviewViewModel(_repository);
  }

  @override
  void dispose() {
    _overview.dispose();
    unawaited(_localRepository?.close());
    super.dispose();
  }

  Future<bool?> _openTransactionForm(BuildContext context) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => TransactionFormScreen(
          createViewModel: () => TransactionFormViewModel(_repository),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ExpenseTrackerApp.appName,
      theme: AppTheme.light,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('hr')],
      debugShowCheckedModeBanner: false,
      home: OverviewScreen(
        title: ExpenseTrackerApp.appName,
        viewModel: _overview,
        onAddTransaction: _openTransactionForm,
      ),
    );
  }
}
