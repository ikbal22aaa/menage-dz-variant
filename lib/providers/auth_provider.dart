import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  auth.User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  auth.User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _firebaseUser != null;
  bool get isClient => _userModel?.isClient ?? false;
  bool get isAgent => _userModel?.isAgent ?? false;
  String? get uid => _firebaseUser?.uid;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(auth.User? user) {
    _firebaseUser = user;
    if (user == null) {
      _userModel = null;
    } else {
      loadUserData();
    }
    notifyListeners();
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _firebaseUser = userCredential.user;

      if (_firebaseUser != null) {
        final existingUser =
            await _authService.getUserFromFirestore(_firebaseUser!.uid);
        if (existingUser == null) {
          final newUser = UserModel(
            uid: _firebaseUser!.uid,
            name: _firebaseUser!.displayName ?? '',
            phone: _firebaseUser!.phoneNumber ?? '',
            email: _firebaseUser!.email ?? '',
            photoUrl: _firebaseUser!.photoURL ?? '',
          );
          await _authService.saveUserToFirestore(newUser);
          _userModel = newUser;
        } else {
          _userModel = existingUser;
        }
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _mapFirebaseError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String city,
    required String role,
    List<String>? services,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      _firebaseUser = userCredential.user;

      if (_firebaseUser != null) {
        final newUser = UserModel(
          uid: _firebaseUser!.uid,
          name: name,
          phone: phone,
          email: email,
          city: city,
          role: role == 'agent' ? UserRole.agent : UserRole.client,
          services: services ?? [],
        );
        await _authService.saveUserToFirestore(newUser);
        _userModel = newUser;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _mapFirebaseError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _firebaseUser = null;
    _userModel = null;
    notifyListeners();
  }

  Future<void> loadUserData() async {
    if (_firebaseUser == null) return;

    try {
      _userModel = await _authService.getUserFromFirestore(_firebaseUser!.uid);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (_firebaseUser == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.updateUserProfile(_firebaseUser!.uid, data);
      await loadUserData();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateUserRole(String role) async {
    if (_firebaseUser == null) return;
    await updateUserData({'role': role});
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? city,
    String? district,
    String? photoUrl,
    List<String>? services,
  }) async {
    if (_firebaseUser == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (email != null) data['email'] = email;
      if (city != null) data['city'] = city;
      if (district != null) data['district'] = district;
      if (photoUrl != null) data['photoUrl'] = photoUrl;
      if (services != null) data['services'] = services;

      await _authService.updateUserProfile(_firebaseUser!.uid, data);
      await loadUserData();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  String _mapFirebaseError(String error) {
    if (error.contains('user-not-found')) {
      return 'Aucun compte trouve avec cet email';
    } else if (error.contains('wrong-password')) {
      return 'Mot de passe incorrect';
    } else if (error.contains('email-already-in-use')) {
      return 'Cet email est deja utilise';
    } else if (error.contains('invalid-email')) {
      return 'Email invalide';
    } else if (error.contains('weak-password')) {
      return 'Mot de passe trop faible';
    } else if (error.contains('invalid-credential')) {
      return 'Email ou mot de passe incorrect';
    }
    return 'Une erreur est survenue. Veuillez reessayer.';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
