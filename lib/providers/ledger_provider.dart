import 'package:flutter/foundation.dart';

import '../data/ledger_data.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class LedgerProvider extends ChangeNotifier {
  final List<AccountModel> _accounts = LedgerData.initialAccounts
      .map(
        (item) => AccountModel(
          id: item['id'] as int,
          name: item['name'] as String,
          type: item['type'] as String,
          balance: (item['balance'] as num).toDouble(),
        ),
      )
      .toList();

  final List<CategoryModel> _categories = LedgerData.initialCategories
      .map(
        (item) => CategoryModel(
          id: item['id'] as int,
          name: item['name'] as String,
          type: item['type'] as String,
        ),
      )
      .toList();

  final List<TransactionModel> _transactions = [];

  int _nextAccountId = LedgerData.initialAccounts.length + 1;
  int _nextCategoryId = LedgerData.initialCategories.length + 1;
  int _nextTransactionId = 1;

  // Daftar akun & kategori aktif untuk ditampilkan di UI
  List<AccountModel> get accounts =>
      _accounts.where((a) => !a.isDeleted).toList();

  List<CategoryModel> get categories =>
      _categories.where((c) => !c.isDeleted).toList();

  List<CategoryModel> get expenseCategories =>
      categories.where((c) => c.type == 'expense').toList();

  List<CategoryModel> get incomeCategories =>
      categories.where((c) => c.type == 'income').toList();

  List<TransactionModel> get transactions {
    final sorted = List<TransactionModel>.from(_transactions);
    sorted.sort((a, b) {
      final dateCompare = b.date.compareTo(a.date);
      return dateCompare != 0 ? dateCompare : b.id.compareTo(a.id);
    });
    return sorted;
  }

  double get totalBalance =>
      accounts.fold(0.0, (sum, account) => sum + account.balance);

  // --- CRUD Akun ---

  void addAccount({
    required String name,
    required String type,
    double balance = 0.0,
  }) {
    _accounts.add(
      AccountModel(
        id: _nextAccountId++,
        name: name,
        type: type,
        balance: balance,
      ),
    );
    notifyListeners();
  }

  void updateAccount(AccountModel updated) {
    final index = _accounts.indexWhere((a) => a.id == updated.id);
    if (index == -1) return;
    _accounts[index] = updated;
    notifyListeners();
  }

  void deleteAccount(int id) {
    final isUsed = _transactions.any(
      (tx) => tx.accountId == id || tx.targetAccountId == id,
    );

    if (isUsed) {
      final index = _accounts.indexWhere((a) => a.id == id);
      if (index != -1) {
        _accounts[index] = _accounts[index].copyWith(isDeleted: true);
      }
    } else {
      _accounts.removeWhere((a) => a.id == id);
    }
    notifyListeners();
  }

  // --- CRUD Kategori ---

  void addCategory({required String name, required String type}) {
    _categories.add(
      CategoryModel(id: _nextCategoryId++, name: name, type: type),
    );
    notifyListeners();
  }

  void updateCategory(CategoryModel updated) {
    final index = _categories.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    _categories[index] = updated;
    notifyListeners();
  }

  void deleteCategory(int id) {
    final isUsed = _transactions.any((tx) => tx.categoryId == id);

    if (isUsed) {
      final index = _categories.indexWhere((c) => c.id == id);
      if (index != -1) {
        _categories[index] = _categories[index].copyWith(isDeleted: true);
      }
    } else {
      _categories.removeWhere((c) => c.id == id);
    }
    notifyListeners();
  }

  // --- Transaksi & Saldo ---

  void addTransaction({
    required double amount,
    required String type,
    required int accountId,
    int? targetAccountId,
    int? categoryId,
    required DateTime date,
    String? note,
  }) {
    _transactions.add(
      TransactionModel(
        id: _nextTransactionId++,
        amount: amount,
        type: type,
        accountId: accountId,
        targetAccountId: targetAccountId,
        categoryId: categoryId,
        date: date,
        note: note,
      ),
    );

    _applyBalanceDelta(
      type: type,
      amount: amount,
      accountId: accountId,
      targetAccountId: targetAccountId,
      isRollback: false,
    );
    notifyListeners();
  }

  void deleteTransaction(TransactionModel tx) {
    _applyBalanceDelta(
      type: tx.type,
      amount: tx.amount,
      accountId: tx.accountId,
      targetAccountId: tx.targetAccountId,
      isRollback: true,
    );
    _transactions.removeWhere((item) => item.id == tx.id);
    notifyListeners();
  }

  void _applyBalanceDelta({
    required String type,
    required double amount,
    required int accountId,
    int? targetAccountId,
    required bool isRollback,
  }) {
    final factor = isRollback ? -1.0 : 1.0;

    if (type == 'expense') {
      _updateBalance(accountId, -amount * factor);
    } else if (type == 'income') {
      _updateBalance(accountId, amount * factor);
    } else if (type == 'transfer' && targetAccountId != null) {
      _updateBalance(accountId, -amount * factor);
      _updateBalance(targetAccountId, amount * factor);
    }
  }

  void _updateBalance(int accountId, double delta) {
    final index = _accounts.indexWhere((a) => a.id == accountId);
    if (index == -1) return;
    final acc = _accounts[index];
    _accounts[index] = acc.copyWith(balance: acc.balance + delta);
  }

  // --- Helper Tampilan Riwayat ---

  String getTransactionTitle(TransactionModel tx) {
    if (tx.type == 'transfer') {
      final note = tx.note?.trim();
      return (note != null && note.isNotEmpty) ? note : 'Transfer';
    }

    final cat = _categories.where((c) => c.id == tx.categoryId).firstOrNull;
    if (cat == null) return 'Tanpa Kategori';
    return cat.isDeleted ? '${cat.name} (nonaktif)' : cat.name;
  }

  String getTransactionSubtitle(TransactionModel tx) {
    final sourceLabel = _getAccountLabel(tx.accountId);

    if (tx.type == 'transfer') {
      final targetLabel = _getAccountLabel(tx.targetAccountId);
      return '$sourceLabel ke $targetLabel';
    }

    final note = tx.note?.trim();
    if (note != null && note.isNotEmpty) {
      return '$note • $sourceLabel';
    }
    return sourceLabel;
  }

  String _getAccountLabel(int? accountId) {
    if (accountId == null) return 'Akun';
    final acc = _accounts.where((a) => a.id == accountId).firstOrNull;
    if (acc == null) return 'Akun';
    return acc.isDeleted ? '${acc.name} (nonaktif)' : acc.name;
  }
}
