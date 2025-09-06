// services/attendance_service.dart
import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';

class TeacherAttendanceService {
  late final DioClient _dioClient;

  TeacherAttendanceService(this._dioClient);

  Future<List<dynamic>> getStudents(int classId, int sectionId) async {
    try {
      final res = await _dioClient.client.get(
        '/attendance/attendance/students-by-filter/',
        queryParameters: {'class_id': classId, 'section_id': sectionId},
      );
      return res.data['results'] ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> markAttendance(Map<String, dynamic> data) async {
    try {
      final res = await _dioClient.client.post('/attendance/attendance/', data: data);
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> bulkMarkAttendance(List<dynamic> attendanceList) async {
    try {
      final res = await _dioClient.client.post('/attendance/bulk-attendance/', data: {
        'attendance_list': attendanceList,
      });
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<List<dynamic>> getSummary() async {
    try {
      final res = await _dioClient.client.get('/attendance/attendance-summary/');
      return res.data ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
