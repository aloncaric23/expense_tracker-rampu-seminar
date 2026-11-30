import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/repositories/local_transaction_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'data/services/expense_database_service.dart';
import 'ui/core/app_theme.dart';
import 'ui/main_navigation.dart';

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

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        (_localRepository = LocalTransactionRepository(
          ExpenseDatabaseService(),
        ));
  }

  @override
  void dispose() {
    unawaited(_localRepository?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ExpenseTrackerApp.appName,
      theme: AppTheme.light,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('hr')],
      debugShowCheckedModeBanner: false,
      home: MainNavigation(
        appName: ExpenseTrackerApp.appName,
        repository: _repository,
      ),
    );
  }
}
