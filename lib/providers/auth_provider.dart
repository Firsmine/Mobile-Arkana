import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _user;
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => ApiService.isAuthenticated;

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();
    await ApiService.init();
    if (ApiService.isAuthenticated) {
      final res = await ApiService.get('/me');
      if (res['success'] == true) {
        _user = res['data'];
      } else {
        await ApiService.setToken(null);
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.post('/login', {
      'email': email,
      'password': password,
    }, withToken: false);

    _isLoading = false;
    if (res['success'] == true) {
      _user = res['data']['user'];
      final token = res['data']['token'];
      await ApiService.setToken(token);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String passwordConfirmation, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.post('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'role': role,
    }, withToken: false);

    _isLoading = false;
    if (res['success'] == true) {
      _user = res['data']['user'];
      final token = res['data']['token'];
      await ApiService.setToken(token);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await ApiService.post('/logout', {});
    await ApiService.setToken(null);
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateProfile(String name, String bio, String avatar) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.put('/me', {
      'name': name,
      'bio': bio,
      'avatar': avatar,
    });

    _isLoading = false;
    if (res['success'] == true) {
      _user = res['data'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = res['message'];
      notifyListeners();
      return false;
    }
  }
}
