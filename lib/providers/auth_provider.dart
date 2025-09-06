import 'package:edusync/global/dio_client.dart';
import 'package:edusync/services/storage_service.dart';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  late final DioClient _dioClient;
  late final AuthService _authService;
  late final StorageService _storageService;

  AuthProvider(this._dioClient, this._storageService) {
    _authService = AuthService(_dioClient, _storageService);
    _initializeAuth();
  }

  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;


  bool get isInitialized => _isInitialized;
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  String? get userRole => _currentUser?.role;

  /// Call this during app startup
  Future<void> initializeAuth() async {
  await _authService.initializeAuth();
  _isInitialized = true;
  notifyListeners();
  }

  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.initializeAuth();
      _currentUser = await _authService.getCurrentUser();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _authService.login(username, password);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
