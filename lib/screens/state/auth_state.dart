import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthState extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await AuthService.getCurrentUser();
      if (user != null) {
        _currentUser = user;
        _isLoggedIn = true;
        _error = null;
      } else {
        _currentUser = null;
        _isLoggedIn = false;
      }
    } catch (e) {
      debugPrint("Auth initialization error: $e");
      _currentUser = null;
      _isLoggedIn = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.registerUser(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    if (result['success'] == true) {
      debugPrint("Registration successful, fetching user details...");
      _currentUser = await AuthService.getCurrentUser();
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      debugPrint("Registration failed: ${result['message']}");
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login
  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await AuthService.loginUser(
      email: email,
      password: password,
    );

    if (result['success'] == true) {
      _currentUser = result['user'];
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await AuthService.logout();
    _currentUser = null;
    _isLoggedIn = false;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
