import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_type.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionFormViewModel extends ChangeNotifier {
  TransactionFormViewModel(this._repository, {this.initialTransaction});

  final TransactionRepository _repository;
  final Transaction? initialTransaction;
  Future<List<Category>>? _categories;

  Future<List<Category>>? get categories => _categories;

  void loadCategories(TransactionType type) {
    _categories = _repository.fetchCategories(type: type);
    notifyListeners();
  }
}
