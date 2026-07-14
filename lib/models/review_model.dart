class ReviewModel {
  final String id;
  final String bookingId;
  final String clientId;
  final String clientName;
  final String clientPhotoUrl;
  final String teamId;
  final String teamName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.bookingId,
    required this.clientId,
    required this.clientName,
    this.clientPhotoUrl = '',
    required this.teamId,
    required this.teamName,
    required this.rating,
    this.comment = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'clientId': clientId,
      'clientName': clientName,
      'clientPhotoUrl': clientPhotoUrl,
      'teamId': teamId,
      'teamName': teamName,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] ?? '',
      bookingId: map['bookingId'] ?? '',
      clientId: map['clientId'] ?? '',
      clientName: map['clientName'] ?? '',
      clientPhotoUrl: map['clientPhotoUrl'] ?? '',
      teamId: map['teamId'] ?? '',
      teamName: map['teamName'] ?? '',
      rating: (map['rating'] ?? 1).toInt().clamp(1, 5),
      comment: map['comment'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  String get ratingLabel {
    switch (rating) {
      case 1:
        return 'Mauvais';
      case 2:
        return 'Passable';
      case 3:
        return 'Bien';
      case 4:
        return 'Très bien';
      case 5:
        return 'Excellent';
      default:
        return '$rating';
    }
  }

  @override
  String toString() {
    return 'ReviewModel(id: $id, teamName: $teamName, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReviewModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
