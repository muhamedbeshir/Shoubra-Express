class PaymentMethod {
  final int id;
  final String name;
  final String type;
  final String description;
  final String? icon;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    this.description = '',
    this.icon,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'description': description,
      'icon': icon,
    };
  }

  PaymentMethod copyWith({
    int? id,
    String? name,
    String? type,
    String? description,
    String? icon,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      icon: icon ?? this.icon,
    );
  }

  @override
  String toString() => 'PaymentMethod(id: $id, name: $name, type: $type)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentMethod &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Wallet {
  final double balance;
  final String currency;

  const Wallet({
    this.balance = 0.0,
    this.currency = 'EGP',
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'EGP',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'currency': currency,
    };
  }

  Wallet copyWith({
    double? balance,
    String? currency,
  }) {
    return Wallet(
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
    );
  }

  @override
  String toString() => 'Wallet(balance: $balance $currency)';
}

enum TransactionType {
  deposit,
  withdrawal,
  payment,
  refund;

  static TransactionType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'deposit':
        return TransactionType.deposit;
      case 'withdrawal':
      case 'withdraw':
        return TransactionType.withdrawal;
      case 'payment':
        return TransactionType.payment;
      case 'refund':
        return TransactionType.refund;
      default:
        return TransactionType.payment;
    }
  }

  String get value {
    switch (this) {
      case TransactionType.deposit:
        return 'deposit';
      case TransactionType.withdrawal:
        return 'withdrawal';
      case TransactionType.payment:
        return 'payment';
      case TransactionType.refund:
        return 'refund';
    }
  }
}

class Transaction {
  final int id;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime date;
  final String? reference;

  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    this.description = '',
    required this.date,
    this.reference,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      type: TransactionType.fromString(
          json['type'] as String? ?? 'payment'),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      reference: json['reference'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.value,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'reference': reference,
    };
  }

  bool get isCredit =>
      type == TransactionType.deposit || type == TransactionType.refund;

  bool get isDebit =>
      type == TransactionType.withdrawal || type == TransactionType.payment;

  @override
  String toString() =>
      'Transaction(id: $id, type: ${type.value}, amount: $amount)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
