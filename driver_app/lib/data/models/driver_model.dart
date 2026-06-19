class DriverModel {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final String? vehicleType;
  final String? vehicleModel;
  final String? vehiclePlate;
  final double rating;
  final int totalDeliveries;
  final double totalEarnings;
  final double walletBalance;
  final bool isOnline;
  final double? latitude;
  final double? longitude;
  final String? deliveryArea;
  final DateTime? createdAt;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.photoUrl,
    this.vehicleType,
    this.vehicleModel,
    this.vehiclePlate,
    this.rating = 0.0,
    this.totalDeliveries = 0,
    this.totalEarnings = 0.0,
    this.walletBalance = 0.0,
    this.isOnline = false,
    this.latitude,
    this.longitude,
    this.deliveryArea,
    this.createdAt,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? json['phone_number'] as String? ?? '',
      email: json['email'] as String?,
      photoUrl: json['photo_url'] as String? ?? json['avatar'] as String?,
      vehicleType: json['vehicle_type'] as String?,
      vehicleModel: json['vehicle_model'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      totalDeliveries: json['total_deliveries'] as int? ?? 0,
      totalEarnings: (json['total_earnings'] as num?)?.toDouble() ?? 0.0,
      walletBalance: (json['wallet_balance'] as num?)?.toDouble() ?? 0.0,
      isOnline: json['is_online'] as bool? ?? false,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      deliveryArea: json['delivery_area'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'photo_url': photoUrl,
      'vehicle_type': vehicleType,
      'vehicle_model': vehicleModel,
      'vehicle_plate': vehiclePlate,
      'rating': rating,
      'total_deliveries': totalDeliveries,
      'total_earnings': totalEarnings,
      'wallet_balance': walletBalance,
      'is_online': isOnline,
      'latitude': latitude,
      'longitude': longitude,
      'delivery_area': deliveryArea,
    };
  }

  DriverModel copyWith({
    int? id,
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    String? vehicleType,
    String? vehicleModel,
    String? vehiclePlate,
    double? rating,
    int? totalDeliveries,
    double? totalEarnings,
    double? walletBalance,
    bool? isOnline,
    double? latitude,
    double? longitude,
    String? deliveryArea,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      rating: rating ?? this.rating,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      walletBalance: walletBalance ?? this.walletBalance,
      isOnline: isOnline ?? this.isOnline,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      deliveryArea: deliveryArea ?? this.deliveryArea,
    );
  }
}
