import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthService(this._apiService, this._storageService);

  Future<User?> login(String username, String password) async {
    try {
      final response = await _apiService.login(username, password);
      
      final accessToken = response['access'];
      final refreshToken = response['refresh'];
      final userData = response['user'];
      
      if (accessToken != null && refreshToken != null && userData != null) {
        // Save tokens
        await _storageService.saveTokens(accessToken, refreshToken);
        
        // Save user data
        final user = User.fromJson(userData);
        await _storageService.saveUserData(jsonEncode(user.toJson()));
        await _storageService.saveUserRole(user.role);
        
        // Set auth token for future requests
        _apiService.setAuthToken(accessToken);
        
        return user;
      }
      
      throw 'Invalid response format';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final userDataString = _storageService.getUserData();
      if (userDataString != null) {
        final userData = jsonDecode(userDataString);
        return User.fromJson(userData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await _storageService.getAccessToken();
    return token != null;
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      await _storageService.clearTokens();
      await _storageService.clearUserData();
      _apiService.clearAuthToken();
    }
  }

  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _apiService.refreshToken(refreshToken);
      final newAccessToken = response['access'];
      
      if (newAccessToken != null) {
        await _storageService.saveTokens(newAccessToken, refreshToken);
        _apiService.setAuthToken(newAccessToken);
        return true;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> initializeAuth() async {
    final token = await _storageService.getAccessToken();
    if (token != null) {
      _apiService.setAuthToken(token);
    }
  }
}
