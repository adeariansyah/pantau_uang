class CategoryModel {
  final int id;
  final String name;
  final String type;
  final bool isDeleted;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    this.isDeleted = false,
  });

  CategoryModel copyWith({
    int? id,
    String? name,
    String? type,
    bool? isDeleted,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
