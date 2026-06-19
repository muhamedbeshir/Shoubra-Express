class AddressModel {
  final int id;
  final String label;
  final String fullAddress;
  final double latitude;
  final double longitude;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? landmark;
  final String? phone;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.latitude,
    required this.longitude,
    this.building,
    this.floor,
    this.apartment,
    this.landmark,
    this.phone,
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      label: json['label'] as String? ?? '',
      fullAddress: json['full_address'] as String? ??
          json['fullAddress'] as String? ??
          '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      building: json['building'] as String?,
      floor: json['floor'] as String?,
      apartment: json['apartment'] as String?,
      landmark: json['landmark'] as String?,
      phone: json['phone'] as String?,
      isDefault: json['is_default'] as bool? ??
          json['isDefault'] as bool? ??
          false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'full_address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'building': building,
      'floor': floor,
      'apartment': apartment,
      'landmark': landmark,
      'phone': phone,
      'is_default': isDefault,
    };
  }

  AddressModel copyWith({
    int? id,
    String? label,
    String? fullAddress,
    double? latitude,
    double? longitude,
    String? building,
    String? floor,
    String? apartment,
    String? landmark,
    String? phone,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      apartment: apartment ?? this.apartment,
      landmark: landmark ?? this.landmark,
      phone: phone ?? this.phone,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() => 'AddressModel(id: $id, label: $label, isDefault: $isDefault)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddressModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
