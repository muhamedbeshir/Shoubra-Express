class StoreModel {
  final int id;
  final String name;
  final String description;
  final String? image;
  final String? logo;
  final double rating;
  final double deliveryFee;
  final String deliveryTime;
  final List<String> categories;
  final bool isOpen;
  final String address;
  final double? distance;

  const StoreModel({
    required this.id,
    required this.name,
    this.description = '',
    this.image,
    this.logo,
    this.rating = 0.0,
    this.deliveryFee = 0.0,
    this.deliveryTime = '',
    this.categories = const [],
    this.isOpen = true,
    this.address = '',
    this.distance,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      image: json['image'] as String?,
      logo: json['logo'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ??
          (json['deliveryFee'] as num?)?.toDouble() ??
          0.0,
      deliveryTime: json['delivery_time'] as String? ??
          json['deliveryTime'] as String? ??
          '',
      categories: (json['categories'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isOpen: json['is_open'] as bool? ??
          json['isOpen'] as bool? ??
          true,
      address: json['address'] as String? ?? '',
      distance: (json['distance'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'logo': logo,
      'rating': rating,
      'delivery_fee': deliveryFee,
      'delivery_time': deliveryTime,
      'categories': categories,
      'is_open': isOpen,
      'address': address,
      'distance': distance,
    };
  }

  StoreModel copyWith({
    int? id,
    String? name,
    String? description,
    String? image,
    String? logo,
    double? rating,
    double? deliveryFee,
    String? deliveryTime,
    List<String>? categories,
    bool? isOpen,
    String? address,
    double? distance,
  }) {
    return StoreModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      image: image ?? this.image,
      logo: logo ?? this.logo,
      rating: rating ?? this.rating,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      categories: categories ?? this.categories,
      isOpen: isOpen ?? this.isOpen,
      address: address ?? this.address,
      distance: distance ?? this.distance,
    );
  }

  @override
  String toString() => 'StoreModel(id: $id, name: $name, rating: $rating)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
