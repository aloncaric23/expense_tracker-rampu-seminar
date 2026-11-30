import 'package:expense_tracker/app.dart';
import 'package:expense_tracker/ui/overview/overview_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the ExpenseTracker overview', (tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.text('ExpenseTracker'), findsOneWidget);
  });
}
