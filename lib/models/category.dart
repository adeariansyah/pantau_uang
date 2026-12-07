class CategoryModel {
  final int? id;
  final String name;
  final String type;
  final bool isDeleted;

  const CategoryModel({
    this.id,
    required this.name,
    required this.type,
    this.isDeleted = false,
  });

  // ubah objek CategoryModel menjadi map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  // buat objek CategoryModel dari hasil query SQLite
  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  // buat salinan objek untuk perbarui data properti terbaru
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
