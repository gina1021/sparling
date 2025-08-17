import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;

  // Initialize auth state
  Future<void> initialize() async {
    _setLoading(true);
    try {
      await _apiService.initialize();
      
      // Check if user data is stored
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      
      if (userJson != null) {
        final userData = Map<String, dynamic>.from(
          json.decode(userJson) as Map,
        );
        _user = User.fromJson(userData);
        _isAuthenticated = true;
      }
    } catch (e) {
      _setError('Failed to initialize authentication');
    } finally {
      _setLoading(false);
    }
  }

  // Login
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _apiService.login(username, password);
      
      // Check if response contains user data
      if (response['user'] == null) {
        _setError('Invalid response from server');
        return false;
      }
      
      _user = User.fromJson(response['user']);
      _isAuthenticated = true;
      
      // Save user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', json.encode(_user!.toJson()));
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Register
  Future<bool> register(Map<String, dynamic> userData) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await _apiService.register(userData);
      
      // Check if response contains user data
      if (response['user'] == null) {
        _setError('Invalid response from server');
        return false;
      }
      
      _user = User.fromJson(response['user']);
      _isAuthenticated = true;
      
      // Save user data only if user is not null
      if (_user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(_user!.toJson()));
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _apiService.clearTokens();
      
      // Clear user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      
      _user = null;
      _isAuthenticated = false;
      _clearError();
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to logout');
    } finally {
      _setLoading(false);
    }
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    if (_user == null) return false;
    
    _setLoading(true);
    _clearError();
    
    try {
      final updatedUser = await _apiService.updateProfile(_user!.id, profileData);
      _user = updatedUser;
      
      // Update stored user data only if user is not null
      if (_user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(_user!.toJson()));
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Refresh token
  Future<bool> refreshToken() async {
    try {
      await _apiService.refreshToken();
      return true;
    } catch (e) {
      // If refresh fails, logout user
      await logout();
      return false;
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
}
