import 'package:sqflite/sqflite.dart';

final class ExpenseDatabaseService {
  ExpenseDatabaseService({this.databasePath = 'expense_tracker.db'});

  final String databasePath;
  Future<Database>? _database;

  Future<Database> _getDatabase() async {
    final opening = _database ??= _openDatabase();
    try {
      return await opening;
    } catch (_) {
      if (identical(_database, opening)) _database = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async => openDatabase(
    databasePath,
    version: 3,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: _createSchema,
    onUpgrade: _upgradeSchema,
  );

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        UNIQUE (id, type)
      )
    ''');
    await _createTransactionsTable(db, 'transactions');
    await _createTransactionsIndex(db);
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

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Both versions of the original transaction columns were stored as v1.
    final columns = (await db.rawQuery('PRAGMA table_info(transactions)'))
        .map((column) => column['name'])
        .toSet();
    final (amount, description) = switch (columns) {
      _ when columns.containsAll({'amount_cents', 'description'}) => (
        'amount_cents',
        'description',
      ),
      _
          when oldVersion == 1 &&
              columns.containsAll({'amount_in_cents', 'note'}) =>
        ('amount_in_cents', 'note'),
      _ => throw const FormatException('Unrecognized transactions table.'),
    };

    await _createTransactionsTable(db, 'transactions_v3');
    await db.execute('''
      INSERT INTO transactions_v3
        (id, type, amount_cents, date, category_id, description)
      SELECT id, type, $amount, date, category_id, $description
      FROM transactions
    ''');
    await db.execute('DROP TABLE transactions');
    await db.execute('ALTER TABLE transactions_v3 RENAME TO transactions');
    await _createTransactionsIndex(db);
  }

  Future<void> _createTransactionsTable(Database db, String tableName) {
    return db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount_cents INTEGER NOT NULL
          CHECK (typeof(amount_cents) = 'integer' AND amount_cents > 0),
        date TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        description TEXT,
        FOREIGN KEY (category_id, type) REFERENCES categories (id, type)
      )
    ''');
  }

  Future<void> _createTransactionsIndex(Database db) {
    return db.execute(
      'CREATE INDEX transactions_date_idx ON transactions (date)',
    );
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
    int? limit,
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
      limit: limit,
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

  Future<int> updateTransaction(int id, Map<String, Object?> values) async {
    final db = await _getDatabase();
    return db.update('transactions', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await _getDatabase();
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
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
