class EarningModel {
  final double amount;
  final String period;
  final int deliveries;
  final double distanceKm;
  final double hours;
  final double tips;
  final List<EarningItemModel> items;

  EarningModel({
    required this.amount,
    required this.period,
    this.deliveries = 0,
    this.distanceKm = 0.0,
    this.hours = 0.0,
    this.tips = 0.0,
    this.items = const [],
  });

  factory EarningModel.fromJson(Map<String, dynamic> json) {
    return EarningModel(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      period: json['period'] as String? ?? '',
      deliveries: json['deliveries'] as int? ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      hours: (json['hours'] as num?)?.toDouble() ?? 0.0,
      tips: (json['tips'] as num?)?.toDouble() ?? 0.0,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => EarningItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class EarningItemModel {
  final int orderId;
  final String orderNumber;
  final double amount;
  final DateTime createdAt;

  EarningItemModel({
    required this.orderId,
    required this.orderNumber,
    required this.amount,
    required this.createdAt,
  });

  factory EarningItemModel.fromJson(Map<String, dynamic> json) {
    return EarningItemModel(
      orderId: json['order_id'] as int? ?? 0,
      orderNumber: json['order_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class EarningChartData {
  final List<DateTime> dates;
  final List<double> values;

  EarningChartData({
    required this.dates,
    required this.values,
  });
}
