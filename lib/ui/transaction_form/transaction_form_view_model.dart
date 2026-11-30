import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../data/models/category.dart';
import '../../data/models/transaction.dart';
import '../../data/models/transaction_type.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionFormViewModel extends ChangeNotifier {
  TransactionFormViewModel(this._repository, {Transaction? transaction})
    : _initialTransaction = transaction,
      _type = transaction?.type ?? TransactionType.expense,
      _categoryId = transaction?.categoryId {
    final now = DateTime.now();
    _date = transaction?.date ?? DateTime(now.year, now.month, now.day);
    _categories = _repository.fetchCategories();
  }

  static final firstDate = DateTime(1);
  static final lastDate = DateTime(9999, 12, 31);
  static final _amountPattern = RegExp(r'^([0-9]{1,9})(?:[,.]([0-9]{1,2}))?$');

  final TransactionRepository _repository;
  final Transaction? _initialTransaction;
  late Future<List<Category>> _categories;
  late DateTime _date;
  TransactionType _type;
  int? _categoryId;
  bool _isSaving = false;
  bool _saveFailed = false;
  bool _disposed = false;

  Future<List<Category>> get categories => _categories;
  DateTime get date => _date;
  TransactionType get type => _type;
  bool get isSaving => _isSaving;
  bool get saveFailed => _saveFailed;
  bool get isEditing => _initialTransaction != null;
  String get initialDescription => _initialTransaction?.description ?? '';

  String get initialAmount {
    final cents = _initialTransaction?.amountInCents;
    if (cents == null) return '';
    final fraction = (cents % 100).toString().padLeft(2, '0');
    return '${cents ~/ 100},$fraction';
  }

  List<Category> categoriesForType(List<Category> categories) {
    return categories.where((category) => category.type == _type).toList();
  }

  Category? selectedCategory(List<Category> categories) {
    return categories
        .where(
          (category) => category.id == _categoryId && category.type == _type,
        )
        .firstOrNull;
  }

  void reloadCategories() {
    _categories = _repository.fetchCategories();
    notifyListeners();
  }

  void selectType(TransactionType type) {
    if (_type == type) return;
    _type = type;
    _categoryId = null;
    notifyListeners();
  }

  void selectCategory(Category? category) {
    _categoryId = category?.type == _type ? category?.id : null;
  }

  void selectDate(DateTime date) {
    _date = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  String? validateAmount(String? input) {
    if (_parseAmount(input ?? '') != null) return null;
    return 'Unesi pozitivan iznos s najviše devet znamenki i dvije decimale.';
  }

  String? validateCategory(Category? category) {
    return category != null && category.type == _type
        ? null
        : 'Odaberi kategoriju za odabranu vrstu transakcije.';
  }

  String? validateDate(DateTime? date) {
    return date != null &&
            date.year >= firstDate.year &&
            date.year <= lastDate.year
        ? null
        : 'Odaberi valjan datum.';
  }

  Future<bool> save({
    required String amount,
    required String description,
  }) async {
    if (_isSaving) return false;
    final amountInCents = _parseAmount(amount);
    final categoryId = _categoryId;
    if (amountInCents == null ||
        categoryId == null ||
        validateDate(_date) != null) {
      return false;
    }

    _isSaving = true;
    _saveFailed = false;
    notifyListeners();
    try {
      final initial = _initialTransaction;
      if (initial == null) {
        await _repository.addTransaction(
          type: _type,
          amountInCents: amountInCents,
          date: _date,
          categoryId: categoryId,
          description: description,
        );
      } else {
        await _repository.updateTransaction(
          Transaction(
            id: initial.id,
            type: _type,
            amountInCents: amountInCents,
            date: _date,
            categoryId: categoryId,
            description: description,
          ),
        );
      }
      return true;
    } on Exception {
      _saveFailed = true;
      return false;
    } finally {
      _isSaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  static int? _parseAmount(String input) {
    final match = _amountPattern.firstMatch(input.trim());
    if (match == null) return null;

    final euros = int.parse(match.group(1)!);
    final cents = int.parse((match.group(2) ?? '').padRight(2, '0'));
    final total = euros * 100 + cents;
    return total > 0 ? total : null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
