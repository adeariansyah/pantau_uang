import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class LedgerProvider extends ChangeNotifier {
  List<AccountModel> _accounts = [];
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  // Getters untuk dibaca oleh UI
  List<AccountModel> get accounts => _accounts;
  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  // Filter otomatis daftar kategori khusus Pengeluaran
  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == 'expense').toList();

  // Filter otomatis daftar kategori khusus Pemasukan
  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == 'income').toList();

  // Total akumulasi saldo dari seluruh akun aktif
  double get totalBalance =>
      _accounts.fold(0.0, (sum, account) => sum + account.balance);

  // Memuat seluruh data awal dari SQLite ke memori
  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _accounts = await DatabaseHelper.instance.getActiveAccounts();
      _categories = await DatabaseHelper.instance.getActiveCategories();
      _transactions = await DatabaseHelper.instance.getAllTransactions();
    } catch (e) {
      debugPrint('Error SQLite: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // master data akun
  Future<void> addAccount(AccountModel account) async {
    await DatabaseHelper.instance.insertAccount(account);
    _accounts = await DatabaseHelper.instance.getActiveAccounts();
    notifyListeners();
  }

  Future<void> updateAccount(AccountModel account) async {
    await DatabaseHelper.instance.updateAccount(account);
    _accounts = await DatabaseHelper.instance.getActiveAccounts();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }

  Future<void> deleteAccount(int id) async {
    await DatabaseHelper.instance.deleteAccount(id);
    _accounts = await DatabaseHelper.instance.getActiveAccounts();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }

  // master aksi category
  Future<void> addCategory(CategoryModel category) async {
    await DatabaseHelper.instance.insertCategory(category);
    _categories = await DatabaseHelper.instance.getActiveCategories();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await DatabaseHelper.instance.updateCategory(category);
    _categories = await DatabaseHelper.instance.getActiveCategories();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await DatabaseHelper.instance.deleteCategory(id);
    _categories = await DatabaseHelper.instance.getActiveCategories();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }

  // aksi transaksi
  Future<void> addTransaction(TransactionModel tx) async {
    await DatabaseHelper.instance.insertTransaction(tx);
    _accounts = await DatabaseHelper.instance.getActiveAccounts();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }

  // aksi rollback
  Future<void> deleteTransaction(TransactionModel tx) async {
    await DatabaseHelper.instance.deleteTransaction(tx);
    _accounts = await DatabaseHelper.instance.getActiveAccounts();
    _transactions = await DatabaseHelper.instance.getAllTransactions();
    notifyListeners();
  }
}
