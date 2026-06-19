import 'product_model.dart';

class CartItem {
  final int id;
  final ProductModel product;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  const CartItem({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.unitPrice = 0.0,
    this.totalPrice = 0.0,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'] as Map<String, dynamic>?;
    final quantity = (json['quantity'] as num?)?.toInt() ?? 1;
    final unitPrice =
        (json['unit_price'] as num?)?.toDouble() ??
        (json['unitPrice'] as num?)?.toDouble() ??
        0.0;

    return CartItem(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      product: productJson != null
          ? ProductModel.fromJson(productJson)
          : ProductModel(
              id: json['product_id'] ?? 0,
              name: json['product_name'] ?? '',
              price: unitPrice,
              categoryId: json['category_id'] ?? 0,
              storeId: json['store_id'] ?? 0,
            ),
      quantity: quantity,
      unitPrice: unitPrice,
      totalPrice: (json['total_price'] as num?)?.toDouble() ??
          (json['totalPrice'] as num?)?.toDouble() ??
          unitPrice * quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }

  CartItem copyWith({
    int? id,
    ProductModel? product,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }

  @override
  String toString() =>
      'CartItem(id: $id, product: ${product.name}, qty: $quantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Cart {
  final String id;
  final List<CartItem> items;
  final int? storeId;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final String? couponCode;

  const Cart({
    required this.id,
    this.items = const [],
    this.storeId,
    this.subtotal = 0.0,
    this.deliveryFee = 0.0,
    this.discount = 0.0,
    this.total = 0.0,
    this.couponCode,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    final itemsData = (json['items'] ?? json['data'] ?? []) as List<dynamic>;
    final List<CartItem> items = itemsData
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final double computedSubtotal =
        items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
    final double subtotal =
        (json['subtotal'] as num?)?.toDouble() ?? computedSubtotal;
    final double deliveryFee = (json['delivery_fee'] as num?)?.toDouble() ??
        (json['deliveryFee'] as num?)?.toDouble() ??
        0.0;
    final double discount =
        (json['discount'] as num?)?.toDouble() ?? 0.0;
    final double total = (json['total'] as num?)?.toDouble() ??
        (subtotal + deliveryFee - discount);
    final int? storeId = json['store_id'] is int
        ? json['store_id'] as int
        : json['storeId'] is int
            ? json['storeId'] as int
            : json['store_id'] != null
                ? int.tryParse(json['store_id'].toString())
                : json['storeId'] != null
                    ? int.tryParse(json['storeId'].toString())
                    : null;

    return Cart(
      id: json['id']?.toString() ?? '',
      items: items,
      storeId: storeId,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      discount: discount,
      total: total,
      couponCode: json['coupon_code'] as String? ??
          json['couponCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((e) => e.toJson()).toList(),
      'store_id': storeId,
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'discount': discount,
      'total': total,
      'coupon_code': couponCode,
    };
  }

  Cart copyWith({
    String? id,
    List<CartItem>? items,
    int? storeId,
    double? subtotal,
    double? deliveryFee,
    double? discount,
    double? total,
    String? couponCode,
  }) {
    return Cart(
      id: id ?? this.id,
      items: items ?? this.items,
      storeId: storeId ?? this.storeId,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      couponCode: couponCode ?? this.couponCode,
    );
  }

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  @override
  String toString() =>
      'Cart(id: $id, items: ${items.length}, total: $total)';
}
