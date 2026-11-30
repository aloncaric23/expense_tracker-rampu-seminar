import 'dart:async';

import 'package:expense_tracker/data/models/category.dart' as data;
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/ui/transaction_form/transaction_form_screen.dart';
import 'package:expense_tracker/ui/transaction_form/transaction_form_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  testWidgets(
    'shows category loading, recovers from a read error and opens the form',
    (tester) async {
      final pending = Completer<List<data.Category>>();
      final repository = FakeTransactionRepository()
        ..categoryLoader = () => pending.future;
      addTearDown(repository.close);

      await _openForm(tester, repository);

      final progress = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(progress.semanticsLabel, 'Učitavanje kategorija');
      expect(find.text('Spremi'), findsNothing);
      pending.completeError(Exception('Test category read failure'));
      await tester.pumpAndSettle();
      expect(find.text('Kategorije nisu dostupne.'), findsOneWidget);

      repository.categoryLoader = null;
      await tester.tap(find.text('Pokušaj ponovno'));
      await tester.pumpAndSettle();
      expect(find.text('Kategorija'), findsOneWidget);
      expect(find.text('Spremi'), findsOneWidget);
    },
  );

  testWidgets('clears the selected expense category when switching to income', (
    tester,
  ) async {
    final repository = FakeTransactionRepository();
    addTearDown(repository.close);
    await _openForm(tester, repository);
    await tester.pumpAndSettle();

    await _chooseCategory(tester, testExpenseCategory.name);
    await tester.enterText(find.byType(TextFormField).first, '0,01');
    await tester.tap(find.text('Prihod'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spremi'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Odaberi kategoriju'), findsOneWidget);
    expect(repository.writeAttempts, isEmpty);
    await _chooseCategory(tester, testIncomeCategory.name);
    await tester.tap(find.text('Spremi'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionFormScreen), findsNothing);
    final saved = repository.savedTransactions.single;
    expect(saved.type, TransactionType.income);
    expect(saved.categoryId, testIncomeCategory.id);
    expect(saved.amountInCents, 1);
    expect(saved.description, isNull);
  });

  testWidgets(
    'blocks a second submission, preserves fields after a failure and lets users retry',
    (tester) async {
      final pending = Completer<void>();
      final repository = FakeTransactionRepository()
        ..beforeWrite = () => pending.future;
      addTearDown(repository.close);
      await _openForm(tester, repository);
      await tester.pumpAndSettle();

      await _chooseCategory(tester, testExpenseCategory.name);
      await tester.enterText(find.byType(TextFormField).first, '12,34');
      await tester.enterText(find.byType(TextFormField).last, 'Testni opis');
      await tester.tap(find.text('Spremi'));
      await tester.pump();

      final savingButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Spremanje…'),
      );
      expect(savingButton.onPressed, isNull);
      expect(repository.writeAttempts, hasLength(1));
      pending.completeError(Exception('Test write failure'));
      await tester.pumpAndSettle();

      expect(
        find.text('Spremanje nije uspjelo. Pokušaj ponovno.'),
        findsOneWidget,
      );
      expect(find.text('12,34'), findsOneWidget);
      expect(find.text('Testni opis'), findsOneWidget);
      expect(find.byType(TransactionFormScreen), findsOneWidget);
      expect(repository.savedTransactions, isEmpty);

      repository.beforeWrite = null;
      await tester.tap(find.text('Spremi'));
      await tester.pumpAndSettle();

      expect(find.byType(TransactionFormScreen), findsNothing);
      expect(repository.writeAttempts, hasLength(2));
      final saved = repository.savedTransactions.single;
      expect(saved.amountInCents, 1234);
      expect(saved.categoryId, testExpenseCategory.id);
      expect(saved.description, 'Testni opis');
    },
  );
}

Future<void> _openForm(
  WidgetTester tester,
  FakeTransactionRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('hr')],
      home: Builder(
        builder: (context) => Scaffold(
          body: FilledButton(
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => TransactionFormScreen(
                    createViewModel: () => TransactionFormViewModel(repository),
                  ),
                ),
              );
            },
            child: const Text('Otvori obrazac'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Otvori obrazac'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _chooseCategory(WidgetTester tester, String name) async {
  await tester.tap(find.byIcon(Icons.arrow_drop_down));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}
