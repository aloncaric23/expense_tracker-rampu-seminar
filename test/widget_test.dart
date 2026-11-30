import 'package:expense_tracker/app.dart';
import 'package:expense_tracker/ui/overview/overview_screen.dart';
import 'package:expense_tracker/ui/overview/widgets/recent_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows totals and only the five most recent transactions', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(OverviewScreen), findsOneWidget);
    expect(find.text('ExpenseTracker'), findsOneWidget);
    expect(find.text('1.871,10 €'), findsOneWidget);
    expect(find.text('2.700,00 €'), findsOneWidget);
    expect(find.text('828,90 €'), findsOneWidget);
    expect(find.byType(TransactionTile), findsNWidgets(5));
    expect(find.text('Pretplate'), findsNothing);
    expect(find.text('Dodaj transakciju'), findsOneWidget);
  });

  testWidgets('adds a transaction and refreshes the summary and recent list', (
    tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dodaj transakciju'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Namirnice · Rashod'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '12,34');
    await tester.tap(find.text('Spremi'));
    await tester.pumpAndSettle();

    expect(find.text('Transakcija je dodana.'), findsOneWidget);
    expect(find.text('1.858,76 €'), findsOneWidget);
    expect(find.text('841,24 €'), findsOneWidget);
    expect(find.text('−12,34 €'), findsOneWidget);
    expect(find.byType(TransactionTile), findsNWidgets(5));
    expect(find.text('Honorari'), findsNothing);
  });

  testWidgets(
    'keeps the dashboard usable on a narrow display with large text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ExpenseTrackerApp());
      await tester.pumpAndSettle();
      expect(find.text('Ukupni saldo'), findsOneWidget);
      expect(find.text('Dodaj transakciju'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
