import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  String? _token;
  User? _user;
  bool _isAuthenticated = false;
  bool _isInitialized = false;
  bool _isLoading = false;

  String? get token => _token;
  User? get user => _user;
  String get userName => _user?.name ?? 'User';
  bool get isAuthenticated => _isAuthenticated;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('access_token');

      if (_token != null && _token!.isNotEmpty) {
        _apiService.setToken(_token!);
        final userJson = prefs.getString('user_data');
        if (userJson != null && userJson.isNotEmpty) {
          _user = User.fromJson(jsonDecode(userJson));
          _isAuthenticated = true;
        } else {
          try {
            final profile = await _apiService.getProfile();
            _user = User.fromJson(profile);
            _isAuthenticated = true;
          } catch (_) {
            _isAuthenticated = false;
            _token = null;
            _apiService.clearToken();
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading auth data: $e');
      _isAuthenticated = false;
      _token = null;
      _user = null;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ✅ FIX REGISTER
  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // ApiService.register() sudah mengembalikan data dari response.data['data']
      final result = await _apiService.register(name, email, password);

      debugPrint('📥 Register result: $result');

      // CEK APAKAH DATA VALID
      if (result == null) {
        throw Exception('Response dari server kosong');
      }

      // ✅ LANGSUNG AKSES result, BUKAN result['data']
      _token = result['access_token']?.toString();
      _user = User.fromJson(result['user']);
      _isAuthenticated = true;

      if (_token == null || _token!.isEmpty) {
        throw Exception('Token tidak ditemukan dalam response');
      }

      // SIMPAN KE STORAGE
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', _token!);
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      _apiService.setToken(_token!);
      _isLoading = false;
      notifyListeners();

      debugPrint('✅ Register success!');
    } catch (e) {
      debugPrint('❌ Register error: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // ✅ FIX LOGIN
  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // ApiService.login() sudah mengembalikan data dari response.data['data']
      final result = await _apiService.login(email, password);

      debugPrint('📥 Login result: $result');

      if (result == null) {
        throw Exception('Response dari server kosong');
      }

      // ✅ LANGSUNG AKSES result, BUKAN result['data']
      _token = result['access_token']?.toString();
      _user = User.fromJson(result['user']);
      _isAuthenticated = true;

      if (_token == null || _token!.isEmpty) {
        throw Exception('Token tidak ditemukan dalam response');
      }

      // SIMPAN KE STORAGE
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', _token!);
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      _apiService.setToken(_token!);
      _isLoading = false;
      notifyListeners();

      debugPrint('✅ Login success!');
    } catch (e) {
      debugPrint('❌ Login error: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      if (_token != null && _token!.isNotEmpty) {
        await _apiService.logout(_token!);
      }

      _token = null;
      _user = null;
      _isAuthenticated = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
      await prefs.remove('user_data');

      notifyListeners();
    } catch (e) {
      debugPrint('Error logging out: $e');
    }
  }

  Future<void> refreshProfile() async {
    try {
      final userData = await _apiService.getProfile();
      // ApiService.getProfile() sudah mengembalikan data dari response.data['data']
      _user = User.fromJson(userData);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      notifyListeners();
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    }
  }
}
