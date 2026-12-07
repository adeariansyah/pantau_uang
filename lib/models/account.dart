class AccountModel {
  final int? id;
  final String name;
  final String type;
  final double balance;
  final bool isDeleted;

  const AccountModel({
    this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    this.isDeleted = false,
  });

  // mapping objek AccountModel untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  // buat objek AccountModel dari hasil query SQLite
  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      balance: (map['balance'] as num).toDouble(),
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  // buat salinan objek untuk perbarui sebagian properti
  // menimpa data yang lama dengan data terbaru
  AccountModel copyWith({
    int? id,
    String? name,
    String? type,
    double? balance,
    bool? isDeleted,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
