class CartItemModel {
  final int id;
  final int productId;
  final String productName;
  final String? productImage;
  final double price;
  final int quantity;
  final double? oldPrice;
  final String unit;
  final bool inStock;
  final int storeId;
  final String? storeName;
  final List<Map<String, dynamic>>? addons;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.productImage,
    required this.price,
    required this.quantity,
    this.oldPrice,
    this.unit = '',
    this.inStock = true,
    required this.storeId,
    this.storeName,
    this.addons,
  });

  double get totalPrice => price * quantity;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      productId: json['product_id'] is int
          ? json['product_id']
          : json['productId'] is int
              ? json['productId']
              : int.tryParse((json['product_id'] ?? json['productId'] ?? '0').toString()) ?? 0,
      productName: json['product_name'] as String? ??
          json['productName'] as String? ??
          json['name'] as String? ??
          '',
      productImage: json['product_image'] as String? ??
          json['productImage'] as String? ??
          json['image'] as String?,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] is int
          ? json['quantity']
          : int.tryParse((json['quantity'] ?? '0').toString()) ?? 1,
      oldPrice: (json['old_price'] as num?)?.toDouble() ??
          (json['oldPrice'] as num?)?.toDouble(),
      unit: json['unit'] as String? ?? '',
      inStock: json['in_stock'] as bool? ??
          json['inStock'] as bool? ??
          true,
      storeId: json['store_id'] is int
          ? json['store_id']
          : json['storeId'] is int
              ? json['storeId']
              : int.tryParse((json['store_id'] ?? json['storeId'] ?? '0').toString()) ?? 0,
      storeName: json['store_name'] as String? ?? json['storeName'] as String?,
      addons: json['addons'] != null
          ? (json['addons'] as List<dynamic>)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'product_image': productImage,
      'price': price,
      'quantity': quantity,
      'old_price': oldPrice,
      'unit': unit,
      'in_stock': inStock,
      'store_id': storeId,
      'store_name': storeName,
      'addons': addons,
    };
  }

  CartItemModel copyWith({
    int? id,
    int? productId,
    String? productName,
    String? productImage,
    double? price,
    int? quantity,
    double? oldPrice,
    String? unit,
    bool? inStock,
    int? storeId,
    String? storeName,
    List<Map<String, dynamic>>? addons,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productImage: productImage ?? this.productImage,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      oldPrice: oldPrice ?? this.oldPrice,
      unit: unit ?? this.unit,
      inStock: inStock ?? this.inStock,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
      addons: addons ?? this.addons,
    );
  }

  @override
  String toString() =>
      'CartItemModel(id: $id, productId: $productId, quantity: $quantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
