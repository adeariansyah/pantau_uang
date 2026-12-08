class TransactionModel {
  final int id;
  final double amount;
  final String type;
  final int accountId;
  final int? targetAccountId;
  final int? categoryId;
  final DateTime date;
  final String? note;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.accountId,
    this.targetAccountId,
    this.categoryId,
    required this.date,
    this.note,
  });
}
