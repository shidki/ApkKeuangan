import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../models/transaction_type.dart';

/// Akses tunggal (singleton) ke database SQLite lokal di perangkat.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _dbName = 'keuangan.db';
  static const _dbVersion = 3;

  static const _txTable = 'transactions';
  static const _accTable = 'accounts';
  static const _catTable = 'categories';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_txTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        date INTEGER NOT NULL,
        account_id INTEGER,
        to_account_id INTEGER
      )
    ''');
    await db.execute('CREATE INDEX idx_date ON $_txTable(date)');
    await _createAccountsTable(db);
    await _createCategoriesTable(db);
    await _seedDefaultAccount(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $_txTable ADD COLUMN account_id INTEGER');
      await _createAccountsTable(db);
      await _createCategoriesTable(db);
      final defaultId = await _seedDefaultAccount(db);
      // Tautkan transaksi lama (tanpa rekening) ke rekening default agar
      // ikut terhitung pada saldo.
      if (defaultId != null) {
        await db.update(_txTable, {'account_id': defaultId},
            where: 'account_id IS NULL');
      }
    }
    if (oldVersion < 3) {
      await db
          .execute('ALTER TABLE $_txTable ADD COLUMN to_account_id INTEGER');
    }
  }

  Future<void> _createAccountsTable(Database db) async {
    await db.execute('''
      CREATE TABLE $_accTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        bank TEXT NOT NULL,
        initial_balance REAL NOT NULL DEFAULT 0,
        color_index INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createCategoriesTable(Database db) async {
    await db.execute('''
      CREATE TABLE $_catTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_index INTEGER NOT NULL DEFAULT 0,
        color_index INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  /// Membuat rekening default bila belum ada. Mengembalikan id-nya (atau null).
  Future<int?> _seedDefaultAccount(Database db) async {
    final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM $_accTable')) ??
        0;
    if (count == 0) {
      return db.insert(_accTable, {
        'name': 'Dompet',
        'bank': 'Tunai',
        'initial_balance': 0.0,
        'color_index': 7,
      });
    }
    return null;
  }

  // ---------- TRANSAKSI ----------

  Future<int> insert(TransactionModel tx) async {
    final db = await database;
    final map = tx.toMap()..remove('id');
    return db.insert(_txTable, map);
  }

  Future<int> update(TransactionModel tx) async {
    final db = await database;
    return db.update(_txTable, tx.toMap(), where: 'id = ?', whereArgs: [tx.id]);
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_txTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TransactionModel>> getAll() async {
    final db = await database;
    final rows = await db.query(_txTable, orderBy: 'date DESC, id DESC');
    return rows.map(TransactionModel.fromMap).toList();
  }

  // ---------- REKENING ----------

  Future<List<Account>> getAccounts() async {
    final db = await database;
    final rows = await db.query(_accTable, orderBy: 'id ASC');
    return rows.map(Account.fromMap).toList();
  }

  Future<int> insertAccount(Account a) async {
    final db = await database;
    final map = a.toMap()..remove('id');
    return db.insert(_accTable, map);
  }

  Future<int> updateAccount(Account a) async {
    final db = await database;
    return db.update(_accTable, a.toMap(), where: 'id = ?', whereArgs: [a.id]);
  }

  Future<int> deleteAccount(int id) async {
    final db = await database;
    // Lepaskan transaksi dari rekening yang dihapus (tidak ikut terhapus).
    await db.update(_txTable, {'account_id': null},
        where: 'account_id = ?', whereArgs: [id]);
    return db.delete(_accTable, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- KATEGORI KUSTOM ----------

  Future<List<Category>> getCustomCategories() async {
    final db = await database;
    final rows = await db.query(_catTable, orderBy: 'id ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insertCategory({
    required String name,
    required TransactionType type,
    required int iconIndex,
    required int colorIndex,
  }) async {
    final db = await database;
    return db.insert(_catTable, {
      'name': name,
      'type': type.value,
      'icon_index': iconIndex,
      'color_index': colorIndex,
    });
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return db.delete(_catTable, where: 'id = ?', whereArgs: [id]);
  }
}
