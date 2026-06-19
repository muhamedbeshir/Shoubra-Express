class ReviewModel {
  final int id;
  final int productId;
  final int userId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final List<String> images;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    this.userName = '',
    this.userAvatar,
    this.rating = 0.0,
    this.comment = '',
    required this.createdAt,
    this.images = const [],
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      productId: json['product_id'] is int
          ? json['product_id']
          : json['productId'] is int
              ? json['productId']
              : int.tryParse(
                    (json['product_id'] ?? json['productId'] ?? '0')
                        .toString()) ??
                  0,
      userId: json['user_id'] is int
          ? json['user_id']
          : json['userId'] is int
              ? json['userId']
              : int.tryParse(
                    (json['user_id'] ?? json['userId'] ?? '0').toString()) ??
                  0,
      userName: json['user_name'] as String? ??
          json['userName'] as String? ??
          json['name'] as String? ??
          '',
      userAvatar: json['user_avatar'] as String? ??
          json['userAvatar'] as String? ??
          json['avatar'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      comment: json['comment'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'] as String)
              : DateTime.now(),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'user_id': userId,
      'user_name': userName,
      'user_avatar': userAvatar,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
      'images': images,
    };
  }

  ReviewModel copyWith({
    int? id,
    int? productId,
    int? userId,
    String? userName,
    String? userAvatar,
    double? rating,
    String? comment,
    DateTime? createdAt,
    List<String>? images,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      images: images ?? this.images,
    );
  }

  @override
  String toString() =>
      'ReviewModel(id: $id, productId: $productId, rating: $rating)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
