import 'package:intl/intl.dart';

final _wholeEuros = NumberFormat.decimalPattern('hr_HR');

String formatEuroAmount(int cents) {
  final euros = (cents ~/ 100).abs();
  final fraction = cents.remainder(100).abs().toString().padLeft(2, '0');
  final sign = cents < 0 ? '−' : '';
  return '$sign${_wholeEuros.format(euros)},$fraction €';
}

String formatTransactionDate(DateTime date) =>
    '${date.day}. ${date.month}. ${date.year}.';
