class PaymentTransactionModel {
  final int id;
  final double amount;
  final String type; // deposit, withdraw, payment, refund
  final String status; // pending, completed, failed
  final String? description;
  final String? reference;
  final DateTime createdAt;

  const PaymentTransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.status,
    this.description,
    this.reference,
    required this.createdAt,
  });

  factory PaymentTransactionModel.fromJson(Map<String, dynamic> json) {
    return PaymentTransactionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      description: json['description'] as String?,
      reference: json['reference'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'status': status,
      'description': description,
      'reference': reference,
      'created_at': createdAt.toIso8601String(),
    };
  }

  String get typeLabel {
    switch (type) {
      case 'deposit':
        return 'إيداع';
      case 'withdraw':
        return 'سحب';
      case 'payment':
        return 'دفع';
      case 'refund':
        return 'استرداد';
      default:
        return type;
    }
  }

  bool get isCredit =>
      type == 'deposit' || type == 'refund';

  bool get isDebit =>
      type == 'withdraw' || type == 'payment';

  @override
  String toString() =>
      'PaymentTransactionModel(id: $id, amount: $amount, type: $type, status: $status)';
}
