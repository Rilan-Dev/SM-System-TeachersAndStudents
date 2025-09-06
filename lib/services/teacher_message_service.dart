// services/message_service.dart
import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';

class TeacherMessageService {
  late final DioClient _dioClient;

  TeacherMessageService(this._dioClient);

  Future<List<dynamic>> getTeacherMessages() async {
    try {
      final res = await _dioClient.client.get('/messaging/teacher/messages/');
      return res.data['results'] ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateMessage(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dioClient.client.put('/messages/$id/', data: data);
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<void> deleteMessage(int id) async {
    try {
      await _dioClient.client.delete('/messages/$id/');
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<void> markMessageAsRead(int messageId) async {
    try {
      await _dioClient.client.put('/messaging/messages/mark-read/$messageId/');
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> data) async {
    try {
      final res = await _dioClient.client.post('/messaging/messages/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendBulk(List<int> recipients, String message) async {
    try {
      final res = await _dioClient.client.post('/messaging/messages/send-bulk/', data: {
        'recipients': recipients,
        'message': message,
      });
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendAnnouncement(Map<String, dynamic> data) async {
    try {
      final res = await _dioClient.client.post('/messaging/messages/send-announcement/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
