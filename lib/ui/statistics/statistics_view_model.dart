import 'package:flutter/foundation.dart';

import '../../data/models/transaction_date_range.dart';
import '../../data/models/transaction_summary.dart';
import '../../data/repositories/transaction_repository.dart';

class StatisticsViewModel extends ChangeNotifier {
  StatisticsViewModel(this._repository, {TransactionDateRange? initialRange})
    : _dateRange = initialRange ?? _currentMonth();

  final TransactionRepository _repository;
  TransactionDateRange _dateRange;
  Future<TransactionSummary>? _summary;

  TransactionDateRange get dateRange => _dateRange;
  Future<TransactionSummary>? get summary => _summary;

  void loadSummary({TransactionDateRange? dateRange}) {
    _dateRange = dateRange ?? _dateRange;
    _summary = _repository.fetchSummary(dateRange: _dateRange);
    notifyListeners();
  }

  static TransactionDateRange _currentMonth() {
    final today = DateTime.now();
    return TransactionDateRange(
      start: DateTime(today.year, today.month),
      end: DateTime(today.year, today.month + 1, 0),
    );
  }
}
