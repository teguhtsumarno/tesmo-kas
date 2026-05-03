import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/transaction_header.dart';
import '../models/category.dart' as cat;
import '../models/theme_preference.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 5, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transaction_headers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        initial_balance REAL NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon TEXT,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        header_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        FOREIGN KEY (header_id) REFERENCES transaction_headers (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE theme_preferences (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        theme_name TEXT NOT NULL DEFAULT 'blue'
      )
    ''');
    
    // Insert kategori default
    await _insertDefaultCategories(db);
    // Insert theme default
    await db.insert('theme_preferences', {'theme_name': 'blue'});
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final defaultExpenseCategories = [
      {'name': 'Makanan', 'type': 'expense', 'is_default': 1},
      {'name': 'Transport', 'type': 'expense', 'is_default': 1},
      {'name': 'Belanja', 'type': 'expense', 'is_default': 1},
      {'name': 'Tagihan', 'type': 'expense', 'is_default': 1},
      {'name': 'Hiburan', 'type': 'expense', 'is_default': 1},
      {'name': 'Kesehatan', 'type': 'expense', 'is_default': 1},
      {'name': 'Lainnya', 'type': 'expense', 'is_default': 1},
    ];
    final defaultIncomeCategories = [
      {'name': 'Gaji', 'type': 'income', 'is_default': 1},
      {'name': 'Bonus', 'type': 'income', 'is_default': 1},
      {'name': 'Investasi', 'type': 'income', 'is_default': 1},
      {'name': 'Hadiah', 'type': 'income', 'is_default': 1},
      {'name': 'Lainnya', 'type': 'income', 'is_default': 1},
    ];
    
    for (var cat in defaultExpenseCategories) {
      await db.insert('categories', cat);
    }
    for (var cat in defaultIncomeCategories) {
      await db.insert('categories', cat);
    }
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transaction_headers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          initial_balance REAL NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL
        )
      ''');
      final defaultHeaderId = await db.insert('transaction_headers', {
        'name': 'Kas Umum',
        'description': 'Data transaksi sebelumnya',
        'initial_balance': 0,
        'created_at': DateTime.now().toIso8601String(),
      });
      try {
        await db.execute('ALTER TABLE transactions ADD COLUMN header_id INTEGER DEFAULT $defaultHeaderId');
      } catch (_) {}
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE transaction_headers ADD COLUMN initial_balance REAL NOT NULL DEFAULT 0');
      } catch (_) {}
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          icon TEXT,
          is_default INTEGER NOT NULL DEFAULT 0
        )
      ''');
      final count = await db.rawQuery('SELECT COUNT(*) as count FROM categories');
      if ((count.first['count'] as int) == 0) {
        await _insertDefaultCategories(db);
      }
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS theme_preferences (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          theme_name TEXT NOT NULL DEFAULT 'blue'
        )
      ''');
      final count = await db.rawQuery('SELECT COUNT(*) as count FROM theme_preferences');
      if ((count.first['count'] as int) == 0) {
        await db.insert('theme_preferences', {'theme_name': 'blue'});
      }
    }
  }

  // ── HEADER CRUD ──────────────────────────────────────────────

  Future<int> insertHeader(TransactionHeader h) async {
    final db = await database;
    return await db.insert('transaction_headers', h.toMap());
  }

  Future<List<TransactionHeader>> getAllHeaders() async {
    final db = await database;
    final result = await db.query('transaction_headers', orderBy: 'created_at DESC');
    return result.map((e) => TransactionHeader.fromMap(e)).toList();
  }

  Future<int> updateHeader(TransactionHeader h) async {
    final db = await database;
    return await db.update('transaction_headers', h.toMap(), where: 'id = ?', whereArgs: [h.id]);
  }

  Future<int> deleteHeader(int id) async {
    final db = await database;
    return await db.delete('transaction_headers', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getHeaderSummary(int headerId) async {
    final db = await database;
    final headerResult = await db.query('transaction_headers', where: 'id = ?', whereArgs: [headerId]);
    final initialBalance = headerResult.isNotEmpty
        ? (headerResult.first['initial_balance'] as num?)?.toDouble() ?? 0
        : 0.0;

    final transactions = await getTransactionsByHeader(headerId);
    double income = 0;
    double expense = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return {
      'initial_balance': initialBalance,
      'income': income,
      'expense': expense,
      'balance': initialBalance + income - expense,
    };
  }

  // ── TRANSACTION CRUD ─────────────────────────────────────────

  Future<int> insertTransaction(FinanceTransaction t) async {
    final db = await database;
    return await db.insert('transactions', t.toMap());
  }

  Future<List<FinanceTransaction>> getTransactionsByHeader(int headerId) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'header_id = ?',
      whereArgs: [headerId],
      orderBy: 'date DESC',
    );
    return result.map((e) => FinanceTransaction.fromMap(e)).toList();
  }

  Future<List<FinanceTransaction>> getTransactionsByHeaderAndMonth(
      int headerId, int year, int month) async {
    final db = await database;
    final start = DateTime(year, month, 1).toIso8601String();
    final end = DateTime(year, month + 1, 1).toIso8601String();
    final result = await db.query(
      'transactions',
      where: 'header_id = ? AND date >= ? AND date < ?',
      whereArgs: [headerId, start, end],
      orderBy: 'date DESC',
    );
    return result.map((e) => FinanceTransaction.fromMap(e)).toList();
  }

  Future<Map<String, double>> getSummaryByHeaderAndMonth(
      int headerId, int year, int month) async {
    final db = await database;
    final headerResult = await db.query('transaction_headers', where: 'id = ?', whereArgs: [headerId]);
    final initialBalance = headerResult.isNotEmpty
        ? (headerResult.first['initial_balance'] as num?)?.toDouble() ?? 0
        : 0.0;

    // Saldo selalu dihitung dari semua transaksi (tidak difilter bulan)
    final allTransactions = await getTransactionsByHeader(headerId);
    double totalIncome = 0;
    double totalExpense = 0;
    for (var t in allTransactions) {
      if (t.type == TransactionType.income) {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    // Pemasukan & pengeluaran difilter per bulan
    final monthTransactions = await getTransactionsByHeaderAndMonth(headerId, year, month);
    double income = 0;
    double expense = 0;
    for (var t in monthTransactions) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return {
      'initial_balance': initialBalance,
      'income': income,
      'expense': expense,
      'balance': initialBalance + totalIncome - totalExpense,
    };
  }

  /// Summary tanpa filter bulan — saldo, pemasukan, pengeluaran semua transaksi
  Future<Map<String, double>> getSummaryByHeader(int headerId) async {
    final db = await database;
    final headerResult = await db.query('transaction_headers', where: 'id = ?', whereArgs: [headerId]);
    final initialBalance = headerResult.isNotEmpty
        ? (headerResult.first['initial_balance'] as num?)?.toDouble() ?? 0
        : 0.0;

    final transactions = await getTransactionsByHeader(headerId);
    double income = 0;
    double expense = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return {
      'initial_balance': initialBalance,
      'income': income,
      'expense': expense,
      'balance': initialBalance + income - expense,
    };
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTransaction(FinanceTransaction t) async {
    final db = await database;
    return await db.update('transactions', t.toMap(),
        where: 'id = ?', whereArgs: [t.id]);
  }

  // ── CATEGORY CRUD ────────────────────────────────────────────

  Future<int> insertCategory(cat.Category c) async {
    final db = await database;
    return await db.insert('categories', c.toMap());
  }

  Future<List<cat.Category>> getAllCategories() async {
    final db = await database;
    final result = await db.query('categories', orderBy: 'type, name');
    return result.map((e) => cat.Category.fromMap(e)).toList();
  }

  Future<List<cat.Category>> getCategoriesByType(cat.CategoryType type) async {
    final db = await database;
    final result = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'name',
    );
    return result.map((e) => cat.Category.fromMap(e)).toList();
  }

  Future<int> updateCategory(cat.Category c) async {
    final db = await database;
    return await db.update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ── THEME CRUD ───────────────────────────────────────────────

  Future<ThemePreference> getThemePreference() async {
    final db = await database;
    final result = await db.query('theme_preferences', limit: 1);
    if (result.isEmpty) {
      await db.insert('theme_preferences', {'theme_name': 'blue'});
      return ThemePreference(id: 1, themeName: 'blue');
    }
    return ThemePreference.fromMap(result.first);
  }

  Future<int> updateThemePreference(String themeName) async {
    final db = await database;
    final existing = await db.query('theme_preferences', limit: 1);
    if (existing.isEmpty) {
      return await db.insert('theme_preferences', {'theme_name': themeName});
    }
    return await db.update(
      'theme_preferences',
      {'theme_name': themeName},
      where: 'id = ?',
      whereArgs: [existing.first['id']],
    );
  }
}
