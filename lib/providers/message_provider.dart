import 'package:edusync/global/dio_client.dart';
import 'package:flutter/material.dart';
import '../services/teacher_message_service.dart';

class MessageProvider extends ChangeNotifier {

  late final DioClient _dioClient;
  late final TeacherMessageService _messageService;


  MessageProvider(this._dioClient) {
    _messageService = TeacherMessageService(_dioClient);
  }

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMessages() async {
    _isLoading = true;
    notifyListeners();
    print('Fetching messages...');
    try {
      final response = await _messageService.getTeacherMessages();
      print('Loaded messages: $response');
      _messages = List<Map<String, dynamic>>.from(response);
      _error = null;
    } catch (e) {
      print('Error fetching messages: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMessage(Map<String, dynamic> data) async {
    try {
      await _messageService.sendMessage(data);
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
      await _messageService.updateMessage(id, data);
      await fetchMessages();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Future<void> deleteMessage(int id) async {
  //   try {
  //     await _messageService.deleteMessage(id);
  //     _messages.removeWhere((m) => m['id'] == id);
  //     notifyListeners();
  //   } catch (e) {
  //     _error = e.toString();
  //     notifyListeners();
  //   }
  // }
}
