import 'package:flutter/foundation.dart';

import '../../data/models/transaction_summary.dart';
import '../../data/repositories/transaction_repository.dart';

class OverviewViewModel extends ChangeNotifier {
  OverviewViewModel(this._repository);

  final TransactionRepository _repository;
  Future<TransactionSummary>? _summary;

  Future<TransactionSummary>? get summary => _summary;

  void loadSummary() {
    _summary = _repository.fetchSummary();
    notifyListeners();
  }
}
