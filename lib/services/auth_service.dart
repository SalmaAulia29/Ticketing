import 'package:flutter/foundation.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<AuthResult> register(String name, String email, String password) async {
    try {
      final result = await _apiService.register(name, email, password);
      final authResult = AuthResult.fromJson(result);
      _apiService.setToken(authResult.accessToken);
      return authResult;
    } catch (e) {
      if (kDebugMode) debugPrint('Register error: $e');
      rethrow;
    }
  }

  Future<AuthResult> login(String email, String password) async {
    try {
      final result = await _apiService.login(email, password);
      final authResult = AuthResult.fromJson(result);
      _apiService.setToken(authResult.accessToken);
      return authResult;
    } catch (e) {
      if (kDebugMode) debugPrint('Login error: $e');
      rethrow;
    }
  }

  Future<void> logout(String token) async {
    try {
      await _apiService.logout(token);
      _apiService.clearToken();
    } catch (e) {
      if (kDebugMode) debugPrint('Logout error: $e');
      _apiService.clearToken();
      rethrow;
    }
  }
}