/// Penyimpanan data sementara berbasis List & Map di memori.
class LedgerData {
  static final List<Map<String, dynamic>> initialAccounts = [
    {'id': 1, 'name': 'Cash', 'type': 'Cash', 'balance': 100000.0},
  ];

  static final List<Map<String, dynamic>> initialCategories = [
    // Kategori Pengeluaran
    {'id': 1, 'name': 'Makanan & Minuman', 'type': 'expense'},
    {'id': 2, 'name': 'Transportasi', 'type': 'expense'},
    {'id': 3, 'name': 'Tagihan', 'type': 'expense'},
    {'id': 4, 'name': 'Kebutuhan Harian', 'type': 'expense'},
    {'id': 5, 'name': 'Hiburan', 'type': 'expense'},
    {'id': 6, 'name': 'Kesehatan', 'type': 'expense'},
    {'id': 7, 'name': 'Pendidikan', 'type': 'expense'},
    {'id': 8, 'name': 'Lain-lain', 'type': 'expense'},
    // Kategori Pemasukan
    {'id': 9, 'name': 'Gaji', 'type': 'income'},
    {'id': 10, 'name': 'Uang Saku', 'type': 'income'},
    {'id': 11, 'name': 'Bonus & Hadiah', 'type': 'income'},
    {'id': 12, 'name': 'Hasil Usaha', 'type': 'income'},
    {'id': 13, 'name': 'Lain-lain', 'type': 'income'},
  ];

  static final List<Map<String, dynamic>> initialTransactions = [];
}

