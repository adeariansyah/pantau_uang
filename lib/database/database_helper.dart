import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pantau_uang.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // tabel account
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // tabel category
    await db.execute('''
      CREATE TABLE categories (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0
    )
    ''');

    // tabel transaction
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        account_id INTEGER NOT NULL,
        target_account_id INTEGER,
        category_id INTEGER,
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (account_id) REFERENCES accounts (id),
        FOREIGN KEY (target_account_id) REFERENCES accounts (id),
        FOREIGN KEY (category_id) REFERENCES categories (id),
      )
    ''');

    //  isi dengan data awal saat database pertama kali dibuat
    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();

    // akun awal
    batch.insert('accounts', {
      'name': 'Cash',
      'type': 'Cash',
      'balance': 0.0,
      'is_deleted': 0,
    });

    // seeder kategori pengeluaran
    const expenseCategories = [
      'Makanan & Minuman',
      'Transportasi',
      'Tagihan',
      'kebutuhan Harian',
      'Hiburan',
      'Kesehatan',
      'Pendidikan',
      'Lain-lain',
    ];

    for (final name in expenseCategories) {
      batch.insert('categories', {
        'name': name,
        'type': 'expense',
        'is_deleted': 0,
      });
    }

    // seeder kategori pemasukan
    const incomeCategories = [
      'Gaji',
      'Uang Saku',
      'Bonus & Hadiah',
      'Hasil usaha',
      'Lain-lain',
    ];

    for (final name in incomeCategories) {
      batch.insert('categories', {
        'name': name,
        'type': 'income',
        'is_deleted': 0,
      });
    }

    await batch.commit(noResult: true);
  }

  // crud account dan category
  // read data account
  Future<List<AccountModel>> getActiveAccounts() async {
    final db = await database;
    final maps = await db.query(
      'accounts',
      where: 'is_deleted = 0',
      orderBy: 'id ASC',
    );
    return maps.map((map) => AccountModel.fromMap(map)).toList();
  }

  // tambah account
  Future<int> insertAccount(AccountModel account) async {
    final db = await database;
    return await db.insert('accounts', account.toMap());
  }

  // edit data account
  Future<int> updateAccount(AccountModel account) async {
    final db = await database;
    return await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  // bagian delete
  Future<void> deleteAccount(int id) async {
    final db = await database;
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) FROM transactions WHERE account_id = ? OR target_account_id = ?',
      [id, id],
    );
    final usageCount = Sqflite.firstIntValue(countResult) ?? 0;

    // soft delete
    if (usageCount > 0) {
      await db.update(
        'accounts',
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      // hard delete
      await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
    }
  }

  // read data kategori
  Future<List<CategoryModel>> getActiveCategories({String? type}) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: type != null ? 'is_deleted = 0 AND type = ?' : 'is_deleted = 0',
      whereArgs: type != null ? [type] : null,
      orderBy: 'id ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  // tambah data category
  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  // edit data category
  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  // hapus data category
  Future<void> deleteCategory(int id) async {
    final db = await database;
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
      [id],
    );
    final usageCount = Sqflite.firstIntValue(countResult) ?? 0;

    // soft delete data category
    if (usageCount > 0) {
      await db.update(
        'categories',
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      // hard delete data category
      await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    }
  }

  // left join account
  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        t.*,
        a.name AS account_name,
        a.is_deleted AS account_is_deleted,
        ta.name AS target_account_name,
        ta.is_deleted AS target_account_is_deleted,
        c.name AS category_name,
        c.is_deleted AS category_is_deleted
      FROM transactions t
      LEFT JOIN accounts a ON t.account_id = a.id
      LEFT JOIN accounts ta ON t.target_account_id = ta.id
      LEFT JOIN categories c ON t.category_id = c.id
      ORDER BY t.date DESC, t.id DESC
    ''');

    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  // method tambah transaksi
  Future<void> insertTransaction(TransactionModel tx) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.insert('transactions', tx.toMap());

      if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
      } else if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
      } else if (tx.type == 'transfer' && tx.targetAccountId != null) {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.targetAccountId],
        );
      }
    });
  }

  // method hapus transaksi
  Future<void> deleteTransaction(TransactionModel tx) async {
    if (tx.id == null) return;
    final db = await database;

    await db.transaction((txn) async {
      // rollback saldo akun terkait ke kondisi sebelum transaksi terjadi
      if (tx.type == 'expense') {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
      } else if (tx.type == 'income') {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
      } else if (tx.type == 'transfer' && tx.targetAccountId != null) {
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [tx.amount, tx.accountId],
        );
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [tx.amount, tx.targetAccountId],
        );
      }

      // hapus baris transaksi dari riwayat
      await txn.delete('transactions', where: 'id = ?', whereArgs: [tx.id]);
    });
  }
}
