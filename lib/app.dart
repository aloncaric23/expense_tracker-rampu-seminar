import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/repositories/demo_transaction_repository.dart';
import 'ui/core/app_theme.dart';
import 'ui/overview/overview_screen.dart';
import 'ui/overview/overview_view_model.dart';

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  static const appName = 'ExpenseTracker';

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  late final DemoTransactionRepository _repository;
  late final OverviewViewModel _overview;

  @override
  void initState() {
    super.initState();
    _repository = DemoTransactionRepository();
    _overview = OverviewViewModel(_repository);
  }

  @override
  void dispose() {
    _overview.dispose();
    unawaited(_repository.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ExpenseTrackerApp.appName,
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: OverviewScreen(
        title: ExpenseTrackerApp.appName,
        viewModel: _overview,
      ),
    );
  }
}
