import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String id;
  final String clientId;
  final String teamId;
  final String teamName;
  final String? teamPhotoUrl;
  final String teamCity;
  final double teamRating;
  final DateTime createdAt;

  FavoriteModel({
    required this.id,
    required this.clientId,
    required this.teamId,
    required this.teamName,
    this.teamPhotoUrl,
    required this.teamCity,
    required this.teamRating,
    required this.createdAt,
  });

  factory FavoriteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FavoriteModel(
      id: doc.id,
      clientId: data['clientId'] ?? '',
      teamId: data['teamId'] ?? '',
      teamName: data['teamName'] ?? '',
      teamPhotoUrl: data['teamPhotoUrl'],
      teamCity: data['teamCity'] ?? '',
      teamRating: (data['teamRating'] ?? 0.0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'clientId': clientId,
      'teamId': teamId,
      'teamName': teamName,
      'teamPhotoUrl': teamPhotoUrl,
      'teamCity': teamCity,
      'teamRating': teamRating,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
