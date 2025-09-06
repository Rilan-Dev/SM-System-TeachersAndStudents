import 'dart:io';

import 'package:dio/dio.dart';
import 'package:edusync/main.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  final Dio _dio;
  final Logger _logger = Logger();

  DioClient()
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    if (kDebugMode) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('accessToken');
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }

            _logger.i('''
➡️ REQUEST
  METHOD: ${options.method}
  URL: ${options.uri}
  HEADERS: ${options.headers}
  QUERY: ${options.queryParameters}
  BODY: ${options.data}
''');

            return handler.next(options);
          },
          onResponse: (response, handler) {
            _logger.i('''
✅ RESPONSE
  STATUS: ${response.statusCode}
  URL: ${response.requestOptions.uri}
  DATA: ${response.data}
''');
            return handler.next(response);
          },
          onError: (error, handler) async {
            _logger.e('''
❌ ERROR
  STATUS: ${error.response?.statusCode}
  URL: ${error.requestOptions.uri}
  MESSAGE: ${error.response?.statusMessage}
  DATA: ${error.response?.data}
''');

            if (error.response?.statusCode == 401) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('accessToken');
              await prefs.remove('user');
              _logger.w('⚠️ Unauthorized → Tokens cleared from storage');
            }

            return handler.next(error);
          },
        ),
      );
    }
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  Dio get client => _dio;

  String handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        if (statusCode == 401) return 'Unauthorized. Please login again.';
        if (statusCode == 403) return 'Forbidden. No access.';
        if (statusCode == 404) return 'Not found.';
        if (statusCode == 500) return 'Server error. Try later.';
        if (data is Map && data['detail'] != null) return data['detail'];
        return 'Unexpected response error.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
        if (error.error is SocketException) return 'No internet connection.';
        return 'Unexpected error.';
      default:
        return 'An error occurred.';
    }
  }
}
