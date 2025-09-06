// services/class_service.dart
import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';

class TeacherClassService {
  late final DioClient _dioClient;

  TeacherClassService(this._dioClient);

  Future<List<dynamic>> getClasses() async {
    try {
      final res = await _dioClient.client.get('/classes/classes/');
      return res.data is List ? res.data : res.data['results'] ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<List<dynamic>> getSections(int classId) async {
    try {
      final res = await _dioClient.client.get('/classes/classes/$classId/sections/');
      return res.data is List ? res.data : res.data['results'] ?? [];
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  Future<Map<String, dynamic>> assignClassTeacher(int teacherId, int classId, int sectionId) async {
    try {
      final res = await _dioClient.client.post('/teachers/class-teacher-mapping/', data: {
        'teacher': teacherId,
        'class_id': classId,
        'section_id': sectionId,
      });
      return res.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
