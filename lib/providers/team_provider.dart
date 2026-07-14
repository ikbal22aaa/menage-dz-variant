import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/team_model.dart';
import '../services/team_service.dart';

class TeamProvider extends ChangeNotifier {
  final TeamService _teamService = TeamService();

  List<TeamModel> _teams = [];
  TeamModel? _selectedTeam;
  bool _isLoading = false;
  String? _error;
  String? _selectedCity;
  String? _selectedService;
  String _searchQuery = '';
  StreamSubscription<List<TeamModel>>? _teamsSubscription;

  List<TeamModel> get teams => _filteredTeams;
  TeamModel? get selectedTeam => _selectedTeam;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCity => _selectedCity;
  String? get selectedService => _selectedService;
  String get searchQuery => _searchQuery;

  List<TeamModel> get _filteredTeams {
    var result = List<TeamModel>.from(_teams);

    if (_selectedCity != null && _selectedCity!.isNotEmpty) {
      result =
          result.where((t) => t.city == _selectedCity).toList();
    }

    if (_selectedService != null && _selectedService!.isNotEmpty) {
      result = result
          .where((t) => t.services.contains(_selectedService))
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      result = result
          .where((t) =>
              t.name.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return result;
  }

  void loadTeams() {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _teamsSubscription?.cancel();
    _teamsSubscription = _teamService.getTeamsStream().listen(
      (teams) {
        _teams = teams;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void loadTeamsByCity(String city) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    _teamsSubscription?.cancel();
    _teamsSubscription = _teamService.getTeamsByCityStream(city).listen(
      (teams) {
        _teams = teams;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void searchTeams(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void filterByCity(String? city) {
    _selectedCity = city;
    notifyListeners();
  }

  void filterByService(String? service) {
    _selectedService = service;
    notifyListeners();
  }

  Future<void> loadTeamDetail(String teamId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedTeam = await _teamService.getTeamById(teamId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearFilters() {
    _selectedCity = null;
    _selectedService = null;
    _searchQuery = '';
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _teamsSubscription?.cancel();
    super.dispose();
  }
}
