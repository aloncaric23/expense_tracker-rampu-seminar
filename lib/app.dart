import 'package:material_ui/material_ui.dart';

import 'ui/core/app_theme.dart';
import 'ui/overview/overview_screen.dart';

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  static const appName = 'ExpenseTracker';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      theme: AppTheme.light,
      home: const OverviewScreen(title: appName),
    );
  }
}
