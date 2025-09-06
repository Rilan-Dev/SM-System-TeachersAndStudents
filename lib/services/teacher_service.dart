import 'package:dio/dio.dart';
import 'package:edusync/global/dio_client.dart';
import 'package:edusync/models/class_teacher_mapping.dart';

class TeacherService {
  late final DioClient _dioClient;

  TeacherService(this._dioClient);

  Future<Map<String, dynamic>> getTeacherProfile() async {
    try {
      final response = await _dioClient.client.get('/teachers/teachers/my_profile/');
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // Class Teacher Mapping
  Future<Map<String, dynamic>> assignClassTeacher(int teacherId, int classId, int sectionId) async {
    try {
      final response = await _dioClient.client.post('/teachers/class-teacher-mapping/', data: {
        'teacher': teacherId,
        'class_id': classId,
        'section_id': sectionId,
      });
      return response.data;
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }

  // services/teacher_service.dart
  Future<List<ClassTeacherMapping>> getClassTeacherMappings() async {
    try {
      final response = await _dioClient.client.get('/teachers/class-teacher-mapping/');
      return (response.data['results'] as List).map((json) => ClassTeacherMapping.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _dioClient.handleError(e);
    }
  }
}
