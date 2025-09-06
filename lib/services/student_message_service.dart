// services/message_service.dart
import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';
import 'package:edusync/models/message.dart';

class StudentMessageService {
  late final DioClient _dioClient;

  StudentMessageService(this._dioClient);

  // Messages
  Future<List<Message>> getMyMessages() async {
    try {
      final response = await _dioClient.client.get('/messaging/student/messages/');
      final results = response.data['results'] as List<dynamic>; // extract the list
      return results.map((json) => Message.fromJson(json as Map<String, dynamic>)).toList();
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

  // Student Endpoints
  Future<Map<String, dynamic>> getStudentProfile() async {
    try {
      final response = await _dioClient.client.get('/students/students/my_profile/');
      return response.data;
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

  Future<Map<String, dynamic>> sendAnnouncement(Map<String, dynamic> data) async {
    try {
      final res = await _dioClient.client.post('/messaging/messages/send-announcement/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
