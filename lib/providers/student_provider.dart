import 'package:edusync/global/dio_client.dart';
import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/message.dart';
import '../services/student_message_service.dart';

class StudentProvider extends ChangeNotifier {
  late final DioClient _dioClient;
  late final StudentMessageService _studentMessageService;

  StudentProvider(this._dioClient) {
    _studentMessageService = StudentMessageService(_dioClient);
  }


  Student? _profile;
  List<Message> _messages = [];
  bool _isLoading = false;
  String? _error;


  Student? get profile => _profile;
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _studentMessageService.getStudentProfile();
      // if (response['results'] != null && response['results'].isNotEmpty) {
      _profile = Student.fromJson(response);
      // }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _studentMessageService.getMyMessages();
      _messages = response.map<Message>((json) => Message.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markMessageAsRead(int messageId) async {
    try {
      await _studentMessageService.markMessageAsRead(messageId);

      // Update local message status
      final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        _messages[messageIndex] = Message.fromJson({
          ..._messages[messageIndex].toJson(),
          'is_read': true,
        });
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
