import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  AuthController() {
    _loadCurrentUser();
  }

  // Load current user from session
  Future<void> _loadCurrentUser() async {
    _setLoading(true);
    try {
      _currentUser = await _authService.getCurrentUser();
      _clearError();
    } catch (e) {
      _setError('Failed to load user session: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Register new user
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? phone,
    String? avatar,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.register(
        username: username,
        email: email,
        password: password,
        phone: phone,
        avatar: avatar,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.login(
        email: email,
        password: password,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout user
  Future<void> logout() async {
    _setLoading(true);

    try {
      await _authService.logout();
      _currentUser = null;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError('Failed to logout: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    String? username,
    String? email,
    String? phone,
    String? avatar,
  }) async {
    if (_currentUser == null) return false;

    _setLoading(true);
    _clearError();

    try {
      _currentUser = await _authService.updateProfile(
        userId: _currentUser!.id!,
        username: username,
        email: email,
        phone: phone,
        avatar: avatar,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add event to attended list
  Future<void> addEventAttended(int eventId) async {
    if (_currentUser == null) return;

    try {
      await _authService.addEventAttended(_currentUser!.id!, eventId);
      // Reload user to get updated data
      await _loadCurrentUser();
    } catch (e) {
      _setError('Failed to add event to attended list: $e');
    }
  }

  // Add ticket to user's tickets
  Future<void> addTicket(int ticketId) async {
    if (_currentUser == null) return;

    try {
      await _authService.addTicket(_currentUser!.id!, ticketId);
      // Reload user to get updated data
      await _loadCurrentUser();
    } catch (e) {
      _setError('Failed to add ticket: $e');
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  // Clear loading state (useful for UI state management)
  void clearLoading() {
    _setLoading(false);
  }

  // Reset controller state (useful when switching between login/signup)
  void resetState() {
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
