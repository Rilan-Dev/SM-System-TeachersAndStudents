// message_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MessageProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  String? _error;

  MessageProvider(this._apiService);

  List<Map<String, dynamic>> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMessages() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.getMessages();
      _messages = List<Map<String, dynamic>>.from(response);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMessage(Map<String, dynamic> data) async {
    try {
      await _apiService.createMessage(data);
      await fetchMessages();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMessage(int id, Map<String, dynamic> data) async {
    try {
      await _apiService.updateMessage(id, data);
      await fetchMessages();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteMessage(int id) async {
    try {
      await _apiService.deleteMessage(id);
      _messages.removeWhere((m) => m['id'] == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
