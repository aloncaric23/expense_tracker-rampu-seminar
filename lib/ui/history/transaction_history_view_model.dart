import 'package:flutter/foundation.dart';

import '../../data/models/transaction.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionHistoryViewModel extends ChangeNotifier {
  TransactionHistoryViewModel(this._repository);

  final TransactionRepository _repository;
  TransactionFilter _filter = const TransactionFilter();
  Future<List<Transaction>>? _transactions;

  TransactionFilter get filter => _filter;
  Future<List<Transaction>>? get transactions => _transactions;

  void loadTransactions({TransactionFilter? filter}) {
    _filter = filter ?? _filter;
    _transactions = _repository.fetchTransactions(filter: _filter);
    notifyListeners();
  }
}
