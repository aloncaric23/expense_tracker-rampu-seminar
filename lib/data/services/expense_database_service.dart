import 'package:sqflite/sqflite.dart';

final class ExpenseDatabaseService {
  Future<Database>? _database;

  Future<Database> _getDatabase() => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    try {
      return await openDatabase(
        'expense_tracker.db',
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
      );
    } on Object {
      _database = null;
      rethrow;
    }
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        UNIQUE (id, type)
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount_cents INTEGER NOT NULL
          CHECK (typeof(amount_cents) = 'integer' AND amount_cents > 0),
        date TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        description TEXT,
        FOREIGN KEY (category_id, type) REFERENCES categories (id, type)
      )
    ''');
    await db.execute(
      'CREATE INDEX transactions_date_idx ON transactions (date)',
    );
    await db.execute('''
      INSERT INTO categories (id, name, type) VALUES
        (1, 'Namirnice', 'expense'),
        (2, 'Plaća', 'income'),
        (3, 'Prijevoz', 'expense'),
        (4, 'Stanovanje', 'expense'),
        (5, 'Honorari', 'income'),
        (6, 'Pretplate', 'expense')
    ''');
  }

  Future<List<Map<String, Object?>>> fetchCategories({String? type}) async {
    final db = await _getDatabase();
    return db.query(
      'categories',
      where: type == null ? null : 'type = ?',
      whereArgs: type == null ? null : [type],
      orderBy: 'id',
    );
  }

  Future<List<Map<String, Object?>>> fetchTransactions({
    int? categoryId,
    String? start,
    String? end,
  }) async {
    final db = await _getDatabase();
    final conditions = [
      if (categoryId != null) 'category_id = ?',
      if (start != null && end != null) 'date BETWEEN ? AND ?',
    ];
    return db.query(
      'transactions',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: [
        ?categoryId,
        if (start != null && end != null) ...[start, end],
      ],
      orderBy: 'date DESC, id DESC',
    );
  }

  Future<Map<String, Object?>?> findTransaction(int id) async {
    final db = await _getDatabase();
    final rows = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.firstOrNull;
  }

  Future<List<Map<String, Object?>>> fetchSummary({
    String? start,
    String? end,
  }) async {
    final db = await _getDatabase();
    final hasRange = start != null && end != null;
    return db.rawQuery(
      '''
      SELECT type, SUM(amount_cents) AS total
      FROM transactions
      ${hasRange ? 'WHERE date BETWEEN ? AND ?' : ''}
      GROUP BY type
    ''',
      [
        if (hasRange) ...[start, end],
      ],
    );
  }

  Future<int> insertTransaction(Map<String, Object?> values) async {
    final db = await _getDatabase();
    return db.insert('transactions', values);
  }

  Future<void> close() async {
    final db = await _database?.then<Database?>(
      (value) => value,
      onError: (Object _, StackTrace _) => null,
    );
    _database = null;
    await db?.close();
  }
}
