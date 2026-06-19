class ProductModel {
  final int id;
  final String name;
  final String description;
  final List<String> images;
  final double price;
  final double? oldPrice;
  final String unit;
  final bool inStock;
  final int categoryId;
  final int storeId;
  final bool isFavorite;
  final double rating;
  final int ratingsCount;

  const ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    this.images = const [],
    required this.price,
    this.oldPrice,
    this.unit = '',
    this.inStock = true,
    required this.categoryId,
    required this.storeId,
    this.isFavorite = false,
    this.rating = 0.0,
    this.ratingsCount = 0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      oldPrice: (json['old_price'] as num?)?.toDouble() ??
          (json['oldPrice'] as num?)?.toDouble(),
      unit: json['unit'] as String? ?? '',
      inStock: json['in_stock'] as bool? ??
          json['inStock'] as bool? ??
          true,
      categoryId: json['category_id'] is int
          ? json['category_id']
          : json['categoryId'] is int
              ? json['categoryId']
              : int.tryParse((json['category_id'] ?? json['categoryId'] ?? '0').toString()) ??
                  0,
      storeId: json['store_id'] is int
          ? json['store_id']
          : json['storeId'] is int
              ? json['storeId']
              : int.tryParse((json['store_id'] ?? json['storeId'] ?? '0').toString()) ??
                  0,
      isFavorite: json['is_favorite'] as bool? ??
          json['isFavorite'] as bool? ??
          false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ratingsCount: json['ratings_count'] as int? ??
          json['ratingsCount'] as int? ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'images': images,
      'price': price,
      'old_price': oldPrice,
      'unit': unit,
      'in_stock': inStock,
      'category_id': categoryId,
      'store_id': storeId,
      'is_favorite': isFavorite,
      'rating': rating,
      'ratings_count': ratingsCount,
    };
  }

  ProductModel copyWith({
    int? id,
    String? name,
    String? description,
    List<String>? images,
    double? price,
    double? oldPrice,
    String? unit,
    bool? inStock,
    int? categoryId,
    int? storeId,
    bool? isFavorite,
    double? rating,
    int? ratingsCount,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      images: images ?? this.images,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      unit: unit ?? this.unit,
      inStock: inStock ?? this.inStock,
      categoryId: categoryId ?? this.categoryId,
      storeId: storeId ?? this.storeId,
      isFavorite: isFavorite ?? this.isFavorite,
      rating: rating ?? this.rating,
      ratingsCount: ratingsCount ?? this.ratingsCount,
    );
  }

  /// Returns the discount percentage if [oldPrice] is set.
  int? get discountPercentage {
    if (oldPrice != null && oldPrice! > 0 && oldPrice! > price) {
      return ((oldPrice! - price) / oldPrice! * 100).round();
    }
    return null;
  }

  @override
  String toString() =>
      'ProductModel(id: $id, name: $name, price: $price, inStock: $inStock)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
