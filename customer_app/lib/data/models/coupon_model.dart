class CouponModel {
  final int id;
  final String code;
  final String? description;
  final double discountValue;
  final String discountType; // percentage, fixed
  final double? minOrderAmount;
  final double? maxDiscount;
  final DateTime? validUntil;
  final bool isValid;
  final bool isUsed;

  const CouponModel({
    required this.id,
    required this.code,
    this.description,
    required this.discountValue,
    required this.discountType,
    this.minOrderAmount,
    this.maxDiscount,
    this.validUntil,
    this.isValid = true,
    this.isUsed = false,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      code: json['code'] as String? ?? '',
      description: json['description'] as String?,
      discountValue: (json['discount_value'] as num?)?.toDouble() ??
          (json['discountValue'] as num?)?.toDouble() ??
          0.0,
      discountType: json['discount_type'] as String? ??
          json['discountType'] as String? ??
          'fixed',
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ??
          (json['minOrderAmount'] as num?)?.toDouble(),
      maxDiscount: (json['max_discount'] as num?)?.toDouble() ??
          (json['maxDiscount'] as num?)?.toDouble(),
      validUntil: json['valid_until'] != null
          ? DateTime.parse(json['valid_until'] as String)
          : json['validUntil'] != null
              ? DateTime.parse(json['validUntil'] as String)
              : null,
      isValid: json['is_valid'] as bool? ??
          json['isValid'] as bool? ??
          true,
      isUsed: json['is_used'] as bool? ??
          json['isUsed'] as bool? ??
          false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'description': description,
      'discount_value': discountValue,
      'discount_type': discountType,
      'min_order_amount': minOrderAmount,
      'max_discount': maxDiscount,
      'valid_until': validUntil?.toIso8601String(),
      'is_valid': isValid,
      'is_used': isUsed,
    };
  }

  double calculateDiscount(double subtotal) {
    if (!isValid || isUsed) return 0.0;
    if (minOrderAmount != null && subtotal < minOrderAmount!) return 0.0;
    if (validUntil != null && DateTime.now().isAfter(validUntil!)) return 0.0;

    double discount;
    if (discountType == 'percentage') {
      discount = subtotal * (discountValue / 100);
      if (maxDiscount != null && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
    } else {
      discount = discountValue;
    }
    return discount;
  }

  @override
  String toString() => 'CouponModel(id: $id, code: $code)';
}
