class TransactionModel {
  final int? id;
  final double amount;
  final String type;
  final int accountId;
  final int? targetAccountId;
  final int? categoryId;
  final DateTime date;
  final String? note;

  // properti left join
  final String? accountName;
  final bool accountIsDeleted;
  final String? targetAccountName;
  final bool targetAccountIsDeleted;
  final String? categoryName;
  final bool categoryIsDeleted;

  const TransactionModel({
    this.id,
    required this.amount,
    required this.type,
    required this.accountId,
    this.targetAccountId,
    this.categoryId,
    required this.date,
    this.note,
    this.accountName,
    this.accountIsDeleted = false,
    this.targetAccountName,
    this.targetAccountIsDeleted = false,
    this.categoryName,
    this.categoryIsDeleted = false,
  });

  // ubah data transaksi menjadi map untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'type': type,
      'account_id': accountId,
      'target_account_id': targetAccountId,
      'category_id': categoryId,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  // baca baris transaksi beserta kolom hasil left join
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] as String,
      accountId: map['account_id'] as int,
      targetAccountId: map['target_account_id'] as int?,
      categoryId: map['category_id'] as int?,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      accountName: map['account_name'] as String?,
      accountIsDeleted: (map['account_is_deleted'] as int? ?? 0) == 1,
      targetAccountName: map['target_account_name'] as String?,
      targetAccountIsDeleted:
          (map['target_account_is_deleted'] as int? ?? 0) == 1,
      categoryName: map['category_name'] as String?,
      categoryIsDeleted: (map['category_is_deleted'] as int? ?? 0) == 1,
    );
  }

  // judul utama baris transaksi di halaman riwayat
  String get displayTitle {
    if (type == 'transfer') {
      if (note != null && note!.trim().isNotEmpty) {
        return note!.trim();
      }
      return 'Transfer';
    }

    final baseCategory = categoryName ?? 'Tanpa Kategori';
    return categoryIsDeleted ? '$baseCategory (nonaktif)' : baseCategory;
  }

  // subteks keterangan di bawah judul pada halaman riwayat
  String get displaySubtitle {
    final sourceLabel = _formatAccountLabel(accountName, accountIsDeleted);

    if (type == 'transfer') {
      final targetLabel = _formatAccountLabel(
        targetAccountName,
        targetAccountIsDeleted,
      );
      return '$sourceLabel ke $targetLabel';
    }

    if (note != null && note!.trim().isNotEmpty) {
      return '${note!.trim()} • $sourceLabel';
    }
    return sourceLabel;
  }

  String _formatAccountLabel(String? name, bool isDeleted) {
    final baseName = name ?? 'Akun';
    return isDeleted ? '$baseName (nonaktif)' : baseName;
  }
}
