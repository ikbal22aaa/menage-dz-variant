class TeamModel {
  final String id;
  final String name;
  final List<String> agentIds;
  final String leaderId;
  final String city;
  final String district;
  final List<String> services;
  final double rating;
  final int totalReviews;
  final bool isAvailable;
  final String photoUrl;
  final String description;
  final DateTime createdAt;

  TeamModel({
    required this.id,
    required this.name,
    this.agentIds = const [],
    this.leaderId = '',
    this.city = '',
    this.district = '',
    this.services = const [],
    this.rating = 0.0,
    this.totalReviews = 0,
    this.isAvailable = true,
    this.photoUrl = '',
    this.description = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'agentIds': agentIds,
      'leaderId': leaderId,
      'city': city,
      'district': district,
      'services': services,
      'rating': rating,
      'totalReviews': totalReviews,
      'isAvailable': isAvailable,
      'photoUrl': photoUrl,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TeamModel.fromMap(Map<String, dynamic> map) {
    return TeamModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      agentIds: List<String>.from(map['agentIds'] ?? []),
      leaderId: map['leaderId'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      photoUrl: map['photoUrl'] ?? '',
      description: map['description'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  TeamModel copyWith({
    String? id,
    String? name,
    List<String>? agentIds,
    String? leaderId,
    String? city,
    String? district,
    List<String>? services,
    double? rating,
    int? totalReviews,
    bool? isAvailable,
    String? photoUrl,
    String? description,
    DateTime? createdAt,
  }) {
    return TeamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      agentIds: agentIds ?? this.agentIds,
      leaderId: leaderId ?? this.leaderId,
      city: city ?? this.city,
      district: district ?? this.district,
      services: services ?? this.services,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      isAvailable: isAvailable ?? this.isAvailable,
      photoUrl: photoUrl ?? this.photoUrl,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  int get memberCount => agentIds.length;

  @override
  String toString() {
    return 'TeamModel(id: $id, name: $name, city: $city, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TeamModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
