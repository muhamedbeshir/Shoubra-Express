class PaymentMethodModel {
  final int id;
  final String type; // card, wallet, cash
  final String label;
  final String? details;
  final String? lastFour;
  final String? expiryDate;
  final String? cardBrand;
  final bool isDefault;

  const PaymentMethodModel({
    required this.id,
    required this.type,
    required this.label,
    this.details,
    this.lastFour,
    this.expiryDate,
    this.cardBrand,
    this.isDefault = false,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      type: json['type'] as String? ?? 'cash',
      label: json['label'] as String? ?? '',
      details: json['details'] as String?,
      lastFour: json['last_four'] as String? ??
          json['lastFour'] as String?,
      expiryDate: json['expiry_date'] as String? ??
          json['expiryDate'] as String?,
      cardBrand: json['card_brand'] as String? ??
          json['cardBrand'] as String?,
      isDefault: json['is_default'] as bool? ??
          json['isDefault'] as bool? ??
          false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'label': label,
      'details': details,
      'last_four': lastFour,
      'expiry_date': expiryDate,
      'card_brand': cardBrand,
      'is_default': isDefault,
    };
  }

  bool get isCard => type == 'card';
  bool get isWallet => type == 'wallet';
  bool get isCash => type == 'cash';

  @override
  String toString() =>
      'PaymentMethodModel(id: $id, type: $type, label: $label)';
}
