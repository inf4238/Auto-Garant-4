import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import '../models/car_model.dart' as car_model;

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';

  final AuthService _authService;
  final DBService _dbService;

  AuthProvider({
    AuthService? authService,
    DBService? dbService,
  })  : _authService = authService ?? AuthService(),
        _dbService = dbService ?? DBService();

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    _currentUser = await _authService.getCurrentUser();
    _isLoading = false;
    notifyListeners();
  }

  // Login, Register, Logout (wie gehabt)

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.login(email: email, password: password);
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null ? null : "Unbekannter Fehler";
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print("Login-Fehler: $e");
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> register(String username, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final user = await _authService.register(
        username: username,
        email: email,
        password: password,
      );
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return user != null ? null : "Unbekannter Fehler";
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print("Registrierungs-Fehler: $e");
      return e.toString();
    }
  }

  // Favoriten-Logik
  Future<void> toggleFavorite(String carId) async {
    if (_currentUser == null) return;
    final isFavorite = _currentUser!.favoriteCarIds.contains(carId);

    if (isFavorite) {
      await _dbService.removeCarFromFavorites(_currentUser!.id, carId);
      _currentUser!.favoriteCarIds.remove(carId);
    } else {
      await _dbService.addCarToFavorites(_currentUser!.id, carId);
      _currentUser!.favoriteCarIds.add(carId);
    }
    notifyListeners();
  }

  // Like-Funktion für Autos
  Future<void> toggleLike(car_model.Car car) async {
    if (_currentUser == null) return;
    await _dbService.toggleLikeOnCar(car.id, _currentUser!.id);
    notifyListeners();
  }
}
