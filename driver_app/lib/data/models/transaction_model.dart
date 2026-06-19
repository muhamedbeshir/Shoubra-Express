class TransactionModel {
  final int id;
  final double amount;
  final String type; // 'deposit' or 'withdraw'
  final String description;
  final String status;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    this.status = 'completed',
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int? ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] as String? ?? 'deposit',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'completed',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  bool get isDeposit => type == 'deposit';
  bool get isWithdraw => type == 'withdraw';
  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';

  String get amountFormatted {
    final sign = isDeposit ? '+' : '-';
    return '$sign${amount.toStringAsFixed(0)}';
  }
}

class WalletModel {
  final double balance;
  final double pendingBalance;
  final List<TransactionModel> transactions;

  WalletModel({
    this.balance = 0.0,
    this.pendingBalance = 0.0,
    this.transactions = const [],
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      pendingBalance: (json['pending_balance'] as num?)?.toDouble() ?? 0.0,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
