class UserModel {
  final int id;
  final String fullName;
  final String phone;
  final String email;
  final String? avatar;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    this.avatar,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      fullName: json['full_name'] as String? ??
          json['fullName'] as String? ??
          json['name'] as String? ??
          '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatar: json['avatar'] as String?,
      isActive: json['is_active'] as bool? ??
          json['isActive'] as bool? ??
          true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'avatar': avatar,
      'is_active': isActive,
    };
  }

  UserModel copyWith({
    int? id,
    String? fullName,
    String? phone,
    String? email,
    String? avatar,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() => 'UserModel(id: $id, fullName: $fullName, phone: $phone)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
