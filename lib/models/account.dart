class AccountModel {
  final int id;
  final String name;
  final String type;
  final double balance;
  final bool isDeleted;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
    this.isDeleted = false,
  });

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
