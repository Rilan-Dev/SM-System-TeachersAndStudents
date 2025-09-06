import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';

class TeacherLeaveService {
  final DioClient _dioClient;

  TeacherLeaveService(this._dioClient);

  Future<List<dynamic>> getMyRequests() async {
    try {
      final response = await _dioClient.client.get('/leave/leave-requests/my_requests/');
      // The response.data is already a List, no need to access 'results'
      return response.data is List ? response.data : [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> getLeaveBalance() async {
    try {
      final response = await _dioClient.client.get('/leave/leave-balance/');
      return response.data['results'].first ?? {};
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> leaveData) async {
    try {
      final response = await _dioClient.client.post(
        '/leave/leave-requests/',
        data: leaveData,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        // Handle validation errors specifically
        final errors = e.response?.data;
        if (errors is Map) {
          throw errors.values
              .expand((errorList) => errorList is List ? errorList : [errorList])
              .join('\n');
        }
      }
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateRequest(int id, Map<String, dynamic> leaveData) async {
    try {
      final response = await _dioClient.client.patch(
        '/leave/leave-requests/$id/',
        data: leaveData,
      );
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<void> deleteRequest(int id) async {
    try {
      await _dioClient.client.delete('/leave/leave-requests/$id/');
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<List<dynamic>> getSubstituteTeachers() async {
    try {
      final response = await _dioClient.client.get('/teachers/teachers/');
      return response.data['results'] ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}