import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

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
}
