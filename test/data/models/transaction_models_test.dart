import 'package:expense_tracker/data/models/transaction.dart';
import 'package:expense_tracker/data/models/transaction_date_range.dart';
import 'package:expense_tracker/data/models/transaction_summary.dart';
import 'package:expense_tracker/data/models/transaction_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Transaction', () {
    Transaction create({required int cents, String? description}) {
      return Transaction(
        id: 1,
        type: TransactionType.expense,
        amountInCents: cents,
        date: DateTime(2024, 2, 29, 23, 59),
        categoryId: 1,
        description: description,
      );
    }

    test(
      'keeps one cent, removes the time and trims the optional description',
      () {
        final transaction = create(cents: 1, description: '  Ručak  ');

        expect(transaction.amountInCents, 1);
        expect(transaction.date, DateTime(2024, 2, 29));
        expect(transaction.description, 'Ručak');
      },
    );

    for (final cents in [0, -1]) {
      test('rejects a non-positive amount of $cents cents', () {
        expect(() => create(cents: cents), throwsArgumentError);
      });
    }

    test('normalizes empty and whitespace-only descriptions to null', () {
      for (final description in [null, '', ' \t\n ']) {
        expect(create(cents: 1, description: description).description, isNull);
      }
    });
  });

  group('TransactionDateRange', () {
    test('accepts a range of one day regardless of endpoint time', () {
      final range = TransactionDateRange(
        start: DateTime(2024, 2, 29, 23),
        end: DateTime(2024, 2, 29, 1),
      );

      expect(range.start, DateTime(2024, 2, 29));
      expect(range.end, range.start);
    });

    test('rejects an end date before the start date', () {
      expect(
        () => TransactionDateRange(
          start: DateTime(2024, 3, 1),
          end: DateTime(2024, 2, 29),
        ),
        throwsArgumentError,
      );
    });
  });

  group('TransactionSummary', () {
    for (final (income, expenses, expected) in [
      (0, 0, 0),
      (31, 30, 1),
      (30, 30, 0),
      (30, 31, -1),
    ]) {
      test(
        'balance of $income income cents and $expenses expense cents is $expected',
        () {
          final summary = TransactionSummary(
            incomeInCents: income,
            expensesInCents: expenses,
          );

          expect(summary.balanceInCents, expected);
        },
      );
    }
  });
}
