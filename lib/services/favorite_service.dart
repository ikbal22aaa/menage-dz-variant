import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/favorite_model.dart';

class FavoriteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _favoritesRef =
      FirebaseFirestore.instance.collection('favorites');

  Stream<List<FavoriteModel>> getFavoritesStream(String clientId) {
    return _favoritesRef
        .where('clientId', isEqualTo: clientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => FavoriteModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<bool> isFavorite(String clientId, String teamId) async {
    final query = await _favoritesRef
        .where('clientId', isEqualTo: clientId)
        .where('teamId', isEqualTo: teamId)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<void> addFavorite(FavoriteModel favorite) async {
    await _favoritesRef.add(favorite.toFirestore());
  }

  Future<void> removeFavorite(String clientId, String teamId) async {
    final query = await _favoritesRef
        .where('clientId', isEqualTo: clientId)
        .where('teamId', isEqualTo: teamId)
        .limit(1)
        .get();
    for (var doc in query.docs) {
      await doc.reference.delete();
    }
  }

  Stream<List<FavoriteModel>> checkFavoritesStream(
      String clientId, List<String> teamIds) {
    if (teamIds.isEmpty) return Stream.value([]);
    return _favoritesRef
        .where('clientId', isEqualTo: clientId)
        .where('teamId', whereIn: teamIds)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => FavoriteModel.fromFirestore(doc))
          .toList();
    });
  }
}
