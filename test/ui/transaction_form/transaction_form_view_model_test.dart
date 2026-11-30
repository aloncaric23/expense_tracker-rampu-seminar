import 'dart:async';

import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:expense_tracker/ui/transaction_form/transaction_form_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_transaction_repository.dart';

void main() {
  late FakeTransactionRepository repository;
  late TransactionFormViewModel viewModel;

  setUp(() {
    repository = FakeTransactionRepository();
    viewModel = TransactionFormViewModel(repository);
  });

  tearDown(() async {
    viewModel.dispose();
    await repository.close();
  });

  group('Amount', () {
    for (final (input, cents) in [
      ('0,01', 1),
      ('0.10', 10),
      (' 12,3 ', 1230),
      ('12', 1200),
      ('999999999,99', 99999999999),
    ]) {
      test('saves "$input" as exactly $cents cents', () async {
        final date = DateTime(2024, 2, 29);
        viewModel.selectCategory(testExpenseCategory);
        viewModel.selectDate(date);

        expect(viewModel.validateAmount(input), isNull);
        expect(await viewModel.save(amount: input, description: ''), isTrue);

        final saved = repository.savedTransactions.single;
        expect(saved.amountInCents, cents);
        expect(saved.date, date);
        expect(saved.type, TransactionType.expense);
        expect(saved.categoryId, testExpenseCategory.id);
        expect(saved.description, isNull);
      });
    }

    for (final input in [
      '',
      '0',
      '0,00',
      '-0,01',
      '0,001',
      '1000000000',
      '1e2',
      '1,2.3',
    ]) {
      test('rejects "$input" before calling the repository', () async {
        viewModel.selectCategory(testExpenseCategory);

        expect(viewModel.validateAmount(input), isNotNull);
        expect(await viewModel.save(amount: input, description: ''), isFalse);
        expect(repository.writeAttempts, isEmpty);
      });
    }
  });

  group('Category and date', () {
    test(
      'filters categories by type and clears the previous selection',
      () async {
        final categories = await viewModel.categories;
        expect(viewModel.categoriesForType(categories), [testExpenseCategory]);
        viewModel.selectCategory(testExpenseCategory);

        viewModel.selectType(TransactionType.income);

        expect(viewModel.categoriesForType(categories), [testIncomeCategory]);
        expect(await viewModel.save(amount: '1', description: ''), isFalse);
        expect(repository.writeAttempts, isEmpty);

        viewModel.selectCategory(testIncomeCategory);
        expect(
          await viewModel.save(amount: '1', description: 'Test income'),
          isTrue,
        );
        expect(
          repository.savedTransactions.single.type,
          TransactionType.income,
        );
        expect(
          repository.savedTransactions.single.categoryId,
          testIncomeCategory.id,
        );
        expect(repository.savedTransactions.single.description, 'Test income');
      },
    );

    test('rejects missing or mismatched categories', () async {
      expect(viewModel.validateCategory(null), isNotNull);
      viewModel.selectCategory(testIncomeCategory);
      expect(viewModel.validateCategory(testIncomeCategory), isNotNull);
      expect(await viewModel.save(amount: '1', description: ''), isFalse);
      expect(repository.writeAttempts, isEmpty);
    });

    test('accepts both date limits and a leap day, rejects missing and out-of-range dates', () async {
      for (final date in [
        DateTime(1),
        DateTime(2024, 2, 29),
        DateTime(9999, 12, 31),
      ]) {
        expect(viewModel.validateDate(date), isNull);
      }
      expect(viewModel.validateDate(null), isNotNull);
      viewModel.selectCategory(testExpenseCategory);

      for (final date in [DateTime(0, 12, 31), DateTime(10000)]) {
        expect(viewModel.validateDate(date), isNotNull);
        viewModel.selectDate(date);
        expect(await viewModel.save(amount: '1', description: ''), isFalse);
      }
      expect(repository.writeAttempts, isEmpty);
    });
  });

  group('Saving', () {
    test('disallows a second write while the first is pending', () async {
      final pending = Completer<void>();
      repository.beforeWrite = () => pending.future;
      viewModel.selectCategory(testExpenseCategory);

      final first = viewModel.save(amount: '1', description: '');
      expect(viewModel.isSaving, isTrue);
      expect(await viewModel.save(amount: '1', description: ''), isFalse);
      expect(repository.writeAttempts, hasLength(1));
      expect(repository.savedTransactions, isEmpty);

      pending.complete();
      expect(await first, isTrue);
      expect(viewModel.isSaving, isFalse);
      expect(repository.savedTransactions, hasLength(1));
    });

    test(
      'reports a failed write and clears the error after a successful retry',
      () async {
        repository.beforeWrite = () async =>
            throw Exception('Test write failure');
        viewModel.selectCategory(testExpenseCategory);

        expect(await viewModel.save(amount: '10', description: ''), isFalse);
        expect(viewModel.saveFailed, isTrue);
        expect(viewModel.isSaving, isFalse);
        expect(repository.savedTransactions, isEmpty);

        repository.beforeWrite = null;
        expect(await viewModel.save(amount: '10', description: ''), isTrue);
        expect(viewModel.saveFailed, isFalse);
        expect(repository.savedTransactions.single.amountInCents, 1000);
      },
    );
  });
}
