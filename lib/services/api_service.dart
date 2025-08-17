import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:edusync/models/message.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class ApiService {
  // static const String baseUrl = 'http://103.180.237.46:8000/api';
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  late Dio _dio;
  final Logger _logger = Logger();

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    if (kDebugMode) {
      _dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          _logger.i('📤 REQUEST => [${options.method}] ${options.uri}');
          _logger.d('Headers: ${options.headers}');
          if (options.data != null) _logger.d('Body: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.i('📥 RESPONSE => [${response.statusCode}] ${response.requestOptions.uri}');
          _logger.d('Response Data: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          _logger.e('❌ ERROR => [${e.response?.statusCode}] ${e.requestOptions.uri}');
          _logger.e('Error Data: ${e.response?.data}');
          return handler.next(e);
        },
      ));
    }
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  // Auth Endpoints
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _dio.post('/auth/login/', data: {
        'username': username,
        'password': password,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post('/auth/token/refresh/', data: {
        'refresh': refreshToken,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout/');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // User Profile
  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final response = await _dio.get('/auth/users/profile/');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Student Endpoints
  Future<Map<String, dynamic>> getStudentProfile() async {
    try {
      final response = await _dio.get('/students/students/my_profile/');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Teacher Endpoints
  Future<Map<String, dynamic>> getTeacherProfile() async {
    try {
      final response = await _dio.get('/teachers/teachers/my_profile/');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Classes and Sections
  Future<List<dynamic>> getClasses() async {
    try {
      final response = await _dio.get('/classes/classes/');
      final data = response.data;
      if (data is List) {
        return data;
      } else if (data is Map && data.containsKey('results')) {
        return data['results'];
      } else {
        throw Exception('Unexpected data format');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getSections(int classId) async {
    try {
      final response = await _dio.get('/classes/classes/$classId/sections/');
      final data = response.data;
      if (data is List) {
        return data;
      } else if (data is Map && data.containsKey('results')) {
        return data['results'];
      } else {
        throw Exception('Unexpected data format');
      }
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Class Teacher Mapping
  Future<Map<String, dynamic>> assignClassTeacher(int teacherId, int classId, int sectionId) async {
    try {
      final response = await _dio.post('/teachers/class-teacher-mapping/', data: {
        'teacher': teacherId,
        'class_id': classId,
        'section_id': sectionId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Messages
  Future<List<Message>> getMyMessages() async {
    try {
      final response = await _dio.get('/messaging/student/messages/');
      final results = response.data['results'] as List<dynamic>; // extract the list
      return results.map((json) => Message.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> sendBulkMessage(List<int> recipients, String message) async {
    try {
      final response = await _dio.post('/messaging/messages/send-bulk/', data: {
        'recipients': recipients,
        'message': message,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }


  Future<Map<String, dynamic>> createMessage(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/messages/', data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getMessages() async {
    try {
      final response = await _dio.get('/messages/');
      return response.data['results']; // paginated
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateMessage(int id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/messages/$id/', data: data);
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteMessage(int id) async {
    try {
      await _dio.delete('/messages/$id/');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> markMessageAsRead(int messageId) async {
    try {
      await _dio.put('/messaging/messages/mark-read/$messageId/');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Leave Management
  Future<List<dynamic>> getLeaveBalance() async {
    try {
      final response = await _dio.get('/leave/leave-balance/');
      return response.data['results'] ?? [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> applyLeave({
    required String leaveType,
    required String duration,
    required String startDate,
    required String endDate,
    required int totalDays,
    required String reason,
    bool isEmergency = false,
  }) async {
    try {
      final response = await _dio.post('/leave/leave-requests/', data: {
        'leave_type': leaveType,
        'duration': duration,
        'start_date': startDate,
        'end_date': endDate,
        'total_days': totalDays,
        'reason': reason,
        'is_emergency': isEmergency,
      });
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getMyLeaveRequests() async {
    try {
      final response = await _dio.get('/leave/leave-requests/my-requests/');
      return response.data ?? [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Attendance
  Future<List<dynamic>> getStudentsByFilter({int? classId, int? sectionId}) async {
    try {
      String url = '/attendance/attendance/students-by-filter/';
      Map<String, dynamic> queryParams = {};
      
      if (classId != null) queryParams['class_id'] = classId;
      if (sectionId != null) queryParams['section_id'] = sectionId;
      
      final response = await _dio.get(url, queryParameters: queryParams);
      return response.data['results'] ?? [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        if (statusCode == 401) {
          return 'Invalid credentials. Please try again.';
        } else if (statusCode == 403) {
          return 'Access denied. You don\'t have permission to perform this action.';
        } else if (statusCode == 404) {
          return 'Resource not found.';
        } else if (statusCode == 500) {
          return 'Server error. Please try again later.';
        } else if (data is Map && data.containsKey('detail')) {
          return data['detail'].toString();
        } else if (data is Map && data.containsKey('message')) {
          return data['message'].toString();
        }
        return 'An error occurred. Please try again.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return 'No internet connection. Please check your network.';
        }
        return 'An unexpected error occurred. Please try again.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
