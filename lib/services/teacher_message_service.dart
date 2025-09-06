// services/message_service.dart
import 'package:dio/dio.dart';
import 'api_service.dart';

class MessageService {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getTeacherMessages() async {
    try {
      final res = await _api.client.get('/messaging/teacher/messages/');
      return res.data['results'] ?? [];
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> data) async {
    try {
      final res = await _api.client.post('/messaging/messages/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendBulk(List<int> recipients, String message) async {
    try {
      final res = await _api.client.post('/messaging/messages/send-bulk/', data: {
        'recipients': recipients,
        'message': message,
      });
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendAnnouncement(Map<String, dynamic> data) async {
    try {
      final res = await _api.client.post('/messaging/messages/send-announcement/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }
}
