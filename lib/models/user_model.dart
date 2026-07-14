enum UserRole { client, agent }

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String photoUrl;
  final UserRole role;
  final String city;
  final String district;
  final List<String> services;
  final bool isAvailable;
  final double rating;
  final int totalReviews;
  final double totalEarnings;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.email = '',
    this.photoUrl = '',
    this.role = UserRole.client,
    this.city = '',
    this.district = '',
    this.services = const [],
    this.isAvailable = true,
    this.rating = 0.0,
    this.totalReviews = 0,
    this.totalEarnings = 0.0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'role': role.name,
      'city': city,
      'district': district,
      'services': services,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalReviews': totalReviews,
      'totalEarnings': totalEarnings,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.client,
      ),
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      isAvailable: map['isAvailable'] ?? true,
      rating: (map['rating'] ?? 0.0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      totalEarnings: (map['totalEarnings'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    UserRole? role,
    String? city,
    String? district,
    List<String>? services,
    bool? isAvailable,
    double? rating,
    int? totalReviews,
    double? totalEarnings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      city: city ?? this.city,
      district: district ?? this.district,
      services: services ?? this.services,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAgent => role == UserRole.agent;
  bool get isClient => role == UserRole.client;

  @override
  String toString() {
    return 'UserModel(uid: $uid, name: $name, phone: $phone, role: ${role.name}, city: $city)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;
}
