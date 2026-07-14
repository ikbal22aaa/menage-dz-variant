import 'package:flutter/foundation.dart';
import '../models/favorite_model.dart';
import '../services/favorite_service.dart';

class FavoriteProvider extends ChangeNotifier {
  final FavoriteService _favoriteService = FavoriteService();

  List<FavoriteModel> _favorites = [];
  Set<String> _favoriteTeamIds = {};
  bool _isLoading = false;

  List<FavoriteModel> get favorites => _favorites;
  Set<String> get favoriteTeamIds => _favoriteTeamIds;
  bool get isLoading => _isLoading;

  Stream<List<FavoriteModel>> getFavoritesStream(String clientId) {
    return _favoriteService.getFavoritesStream(clientId);
  }

  void updateFavoriteStatus(String teamId, bool isFavorite) {
    if (isFavorite) {
      _favoriteTeamIds.add(teamId);
    } else {
      _favoriteTeamIds.remove(teamId);
    }
    notifyListeners();
  }

  Future<void> toggleFavorite({
    required String clientId,
    required String teamId,
    required String teamName,
    String? teamPhotoUrl,
    required String teamCity,
    required double teamRating,
  }) async {
    final isFav = _favoriteTeamIds.contains(teamId);

    if (isFav) {
      await _favoriteService.removeFavorite(clientId, teamId);
      _favoriteTeamIds.remove(teamId);
      _favorites.removeWhere((f) => f.teamId == teamId);
    } else {
      final newFavorite = FavoriteModel(
        id: '',
        clientId: clientId,
        teamId: teamId,
        teamName: teamName,
        teamPhotoUrl: teamPhotoUrl,
        teamCity: teamCity,
        teamRating: teamRating,
        createdAt: DateTime.now(),
      );
      await _favoriteService.addFavorite(newFavorite);
      _favoriteTeamIds.add(teamId);
    }
    notifyListeners();
  }

  bool isFavorite(String teamId) {
    return _favoriteTeamIds.contains(teamId);
  }

  void loadFavorites(String clientId) {
    _isLoading = true;
    notifyListeners();

    _favoriteService.getFavoritesStream(clientId).listen((favorites) {
      _favorites = favorites;
      _favoriteTeamIds = favorites.map((f) => f.teamId).toSet();
      _isLoading = false;
      notifyListeners();
    });
  }
}
