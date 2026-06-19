import 'address_model.dart';
import 'cart_model.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  outForDelivery,
  delivered,
  cancelled,
  refunded;

  String get value {
    return name.replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => '_${match.group(0)!.toLowerCase()}',
    );
  }

  static OrderStatus fromString(String status) {
    final normalized = status
        .replaceAll(' ', '_')
        .toLowerCase();
    return OrderStatus.values.firstWhere(
      (s) => s.name == normalized || s.value == normalized,
      orElse: () => OrderStatus.pending,
    );
  }

  bool get isActive =>
      this == OrderStatus.confirmed ||
      this == OrderStatus.preparing ||
      this == OrderStatus.outForDelivery;

  bool get isFinished =>
      this == OrderStatus.delivered ||
      this == OrderStatus.cancelled ||
      this == OrderStatus.refunded;
}

class OrderModel {
  final int id;
  final String orderNumber;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double total;
  final OrderStatus status;
  final AddressModel? deliveryAddress;
  final String? paymentMethod;
  final String? couponCode;
  final String? note;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final int? storeId;
  final String? storeName;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    this.items = const [],
    this.subtotal = 0.0,
    this.deliveryFee = 0.0,
    this.discount = 0.0,
    this.total = 0.0,
    this.status = OrderStatus.pending,
    this.deliveryAddress,
    this.paymentMethod,
    this.couponCode,
    this.note,
    required this.createdAt,
    this.deliveredAt,
    this.storeId,
    this.storeName,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      orderNumber: json['order_number'] as String? ??
          json['orderNumber'] as String? ??
          '',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) =>
                  CartItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ??
          (json['deliveryFee'] as num?)?.toDouble() ??
          0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.fromString(
        json['status'] as String? ?? 'pending',
      ),
      deliveryAddress: json['delivery_address'] != null
          ? AddressModel.fromJson(
              json['delivery_address'] as Map<String, dynamic>)
          : json['address'] != null
              ? AddressModel.fromJson(
                  json['address'] as Map<String, dynamic>)
              : null,
      paymentMethod: json['payment_method'] as String? ??
          json['paymentMethod'] as String?,
      couponCode: json['coupon_code'] as String? ??
          json['couponCode'] as String?,
      note: json['note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
      deliveredAt: json['delivered_at'] != null
          ? DateTime.parse(json['delivered_at'] as String)
          : json['deliveredAt'] != null
              ? DateTime.parse(json['deliveredAt'] as String)
              : null,
      storeId: json['store_id'] is int
          ? json['store_id']
          : json['storeId'] is int
              ? json['storeId']
              : int.tryParse((json['store_id'] ?? json['storeId'] ?? '0').toString()),
      storeName: json['store_name'] as String? ?? json['storeName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'delivery_fee': deliveryFee,
      'discount': discount,
      'total': total,
      'status': status.value,
      'delivery_address': deliveryAddress?.toJson(),
      'payment_method': paymentMethod,
      'coupon_code': couponCode,
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'delivered_at': deliveredAt?.toIso8601String(),
      'store_id': storeId,
      'store_name': storeName,
    };
  }

  OrderModel copyWith({
    int? id,
    String? orderNumber,
    List<CartItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? discount,
    double? total,
    OrderStatus? status,
    AddressModel? deliveryAddress,
    String? paymentMethod,
    String? couponCode,
    String? note,
    DateTime? createdAt,
    DateTime? deliveredAt,
    int? storeId,
    String? storeName,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      status: status ?? this.status,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      couponCode: couponCode ?? this.couponCode,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      storeId: storeId ?? this.storeId,
      storeName: storeName ?? this.storeName,
    );
  }

  @override
  String toString() =>
      'OrderModel(id: $id, orderNumber: $orderNumber, status: $status)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
