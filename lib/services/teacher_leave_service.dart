// services/leave_service.dart
import 'package:dio/dio.dart';
import 'api_service.dart';

class LeaveService {
  final ApiService _api = ApiService();

  Future<List<dynamic>> getMyRequests() async {
    try {
      final res = await _api.client.get('/leave/leave-requests/my-requests/');
      return res.data ?? [];
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> leaveData) async {
    try {
      final res = await _api.client.post('/leave/leave-requests/', data: leaveData);
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<dynamic> getBalance() async {
    try {
      final res = await _api.client.get('/leave/leave-balance/');
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateRequest(int id, Map<String, dynamic> leaveData) async {
    try {
      final res = await _api.client.patch('/leave/leave-requests/$id/', data: leaveData);
      return res.data;
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }

  Future<void> deleteRequest(int id) async {
    try {
      await _api.client.delete('/leave/leave-requests/$id/');
    } on DioException catch (e) {
      throw _api.handleError(e);
    }
  }
}
