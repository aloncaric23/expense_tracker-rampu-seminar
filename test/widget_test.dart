import 'package:expense_tracker/app.dart';
import 'package:expense_tracker/data/models/transaction_summary.dart';
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/data/repositories/demo_transaction_repository.dart';
import 'package:expense_tracker/ui/core/finance_format.dart';
import 'package:expense_tracker/ui/overview/overview_screen.dart';
import 'package:expense_tracker/ui/overview/widgets/recent_transactions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_transaction_repository.dart';

void main() {
  testWidgets('shows totals and only the five most recent transactions', (
    tester,
  ) async {
    await _pumpDashboard(tester);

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
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.reset);
    final repository = await _pumpDashboard(tester);

    await tester.tap(find.text('Dodaj transakciju'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.tap(find.text('Spremi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unesi pozitivan iznos'), findsOneWidget);
    expect(find.textContaining('Odaberi kategoriju'), findsOneWidget);

    await tester.tap(find.text('Prihod'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    expect(find.text('Namirnice'), findsNothing);
    await tester.tap(find.text('Plaća'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final chosenDate = DateTime(now.year, now.month, now.day + 1);
    await tester.tap(
      find.widgetWithIcon(OutlinedButton, Icons.calendar_today_outlined),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.edit_outlined));
    await tester.pumpAndSettle();
    final dateInput = find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dateInput, '31. 2. 2025.');
    await tester.tap(find.text('U REDU'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);

    await tester.enterText(dateInput, formatTransactionDate(chosenDate));
    await tester.tap(find.text('U REDU'));
    await tester.pumpAndSettle();
    expect(
      find.text('Datum: ${formatTransactionDate(chosenDate)}'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).first, '12,34');
    await tester.enterText(find.byType(TextFormField).last, ' Doplatak ');
    await tester.tap(find.text('Spremi'));
    await tester.pumpAndSettle();

    expect(find.text('Transakcija je dodana.'), findsOneWidget);
    expect(find.text('1.883,44 €'), findsOneWidget);
    expect(find.text('2.712,34 €'), findsOneWidget);
    expect(find.text('+12,34 €'), findsOneWidget);
    expect(find.byType(TransactionTile), findsNWidgets(5));
    expect(find.text('Honorari'), findsNothing);
    final saved = (await repository.fetchTransactions()).first;
    expect(saved.type, TransactionType.income);
    expect(saved.amountInCents, 1234);
    expect(saved.date, chosenDate);
    expect(saved.description, 'Doplatak');
  });

  testWidgets(
    'keeps the dashboard usable on a narrow display with large text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pumpDashboard(tester);
      expect(find.text('Ukupni saldo'), findsOneWidget);
      expect(find.text('Dodaj transakciju'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'shows all zero values on an empty dashboard and labels a deficit',
    (tester) async {
      final repository = FakeTransactionRepository();
      addTearDown(repository.close);
      await tester.pumpWidget(ExpenseTrackerApp(repository: repository));
      await tester.pumpAndSettle();
      expect(find.text('Ukupni saldo'), findsOneWidget);
      expect(find.text('0,00 €'), findsNWidgets(3));
      expect(find.byType(TransactionTile), findsNothing);

      repository.summary = const TransactionSummary(
        incomeInCents: 0,
        expensesInCents: 1,
      );
      repository.publishChange();
      await tester.pumpAndSettle();
      expect(find.text('Negativan saldo'), findsOneWidget);
      expect(find.text('−0,01 €'), findsOneWidget);
    },
  );
}

Future<DemoTransactionRepository> _pumpDashboard(WidgetTester tester) async {
  final repository = DemoTransactionRepository();
  addTearDown(repository.close);
  await tester.pumpWidget(ExpenseTrackerApp(repository: repository));
  await tester.pumpAndSettle();
  return repository;
}
