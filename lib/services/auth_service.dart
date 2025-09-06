import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';
import 'package:edusync/services/storage_service.dart';
import '../models/user.dart';

class AuthService {
  late final DioClient _dioClient;
  final StorageService _storageService;

  AuthService(this._dioClient, this._storageService);

  /// 🔑 Login user and persist tokens + user
  Future<User?> login(String username, String password) async {
    try {
      final response = await _dioClient.client.post(
        '/auth/login/',
        data: {'username': username, 'password': password},
      );

      final accessToken = response.data['access'];
      final refreshToken = response.data['refresh'];
      final userData = response.data['user'];

      if (accessToken != null && refreshToken != null && userData != null) {
        // Save tokens
        await _storageService.saveTokens(accessToken, refreshToken);

        // Save user
        final user = User.fromJson(userData);
        await _storageService.saveUserData(jsonEncode(user.toJson()));
        await _storageService.saveUserRole(user.role);

        // Set token globally
        _dioClient.setAuthToken(accessToken);

        return user;
      }

      throw Exception('Invalid response format');
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  /// 👤 Get currently logged-in user (from local storage)
  Future<User?> getCurrentUser() async {
    try {
      final userDataString = _storageService.getUserData();
      if (userDataString != null) {
        final userData = jsonDecode(userDataString);
        return User.fromJson(userData);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// ✅ Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getAccessToken();
    return token != null;
  }

  /// 🚪 Logout and clear tokens + user data
  Future<void> logout() async {
    try {
      await _dioClient.client.post('/auth/logout/');
    } catch (_) {
      // Continue logout even if server fails
    } finally {
      await _storageService.clearTokens();
      await _storageService.clearUserData();
      _dioClient.clearAuthToken();
    }
  }

  /// ♻️ Refresh token
  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dioClient.client.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );

      final newAccessToken = response.data['access'];
      if (newAccessToken != null) {
        await _storageService.saveTokens(newAccessToken, refreshToken);
        _dioClient.setAuthToken(newAccessToken);
        return true;
      }
      return false;
    } on DioException catch (_) {
      return false;
    }
  }

  /// 🔄 Initialize auth (restore saved token)
  Future<void> initializeAuth() async {
    final token = await _storageService.getAccessToken();
    if (token != null) {
      _dioClient.setAuthToken(token);
    }
  }
}
