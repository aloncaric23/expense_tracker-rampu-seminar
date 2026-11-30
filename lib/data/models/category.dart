import 'transaction_type.dart';

final class Category {
  const Category({required this.id, required this.name, required this.type});

  final int id;
  final String name;
  final TransactionType type;
}
