import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/team_model.dart';

class TeamService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _teamsRef => _firestore.collection('teams');

  Stream<List<TeamModel>> getTeamsStream() {
    return _teamsRef
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                TeamModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  Future<List<TeamModel>> getTeamsByCity(String city) async {
    final snapshot = await _teamsRef
        .where('city', isEqualTo: city)
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => TeamModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<List<TeamModel>> getTeamsByService(String serviceType) async {
    final snapshot = await _teamsRef
        .where('services', arrayContains: serviceType)
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => TeamModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<TeamModel?> getTeamById(String teamId) async {
    final doc = await _teamsRef.doc(teamId).get();
    if (doc.exists && doc.data() != null) {
      return TeamModel.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> updateTeamAvailability(
      String teamId, bool isAvailable) async {
    await _teamsRef.doc(teamId).update({
      'isAvailable': isAvailable,
    });
  }

  Future<void> updateTeamRating(
      String teamId, double rating, int totalReviews) async {
    await _teamsRef.doc(teamId).update({
      'rating': rating,
      'totalReviews': totalReviews,
    });
  }

  Stream<List<TeamModel>> searchTeams(String query, {String? city}) {
    Query ref = _teamsRef.where('isAvailable', isEqualTo: true);

    if (city != null && city.isNotEmpty) {
      ref = ref.where('city', isEqualTo: city);
    }

    return ref
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                TeamModel.fromMap(doc.data() as Map<String, dynamic>))
            .where((team) =>
                team.name.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  Stream<List<TeamModel>> getTeamsByCityStream(String city) {
    return _teamsRef
        .where('city', isEqualTo: city)
        .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                TeamModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }
}
