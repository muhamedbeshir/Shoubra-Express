class CategoryModel {
  final int id;
  final String name;
  final String? icon;
  final String? image;
  final int? parentId;
  final List<CategoryModel> subcategories;

  const CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.image,
    this.parentId,
    this.subcategories = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String?,
      image: json['image'] as String?,
      parentId: json['parent_id'] is int
          ? json['parent_id']
          : json['parentId'] is int
              ? json['parentId']
              : json['parent_id'] != null
                  ? int.tryParse(json['parent_id'].toString())
                  : json['parentId'] != null
                      ? int.tryParse(json['parentId'].toString())
                      : null,
      subcategories: (json['subcategories'] as List<dynamic>?)
              ?.map((e) =>
                  CategoryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'image': image,
      'parent_id': parentId,
      'subcategories': subcategories.map((e) => e.toJson()).toList(),
    };
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? icon,
    String? image,
    int? parentId,
    List<CategoryModel>? subcategories,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      image: image ?? this.image,
      parentId: parentId ?? this.parentId,
      subcategories: subcategories ?? this.subcategories,
    );
  }

  bool get isParent => parentId == null;

  @override
  String toString() =>
      'CategoryModel(id: $id, name: $name, parentId: $parentId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
