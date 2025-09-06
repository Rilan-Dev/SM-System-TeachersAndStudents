import 'package:edusync/global/dio_client.dart';
import 'package:edusync/models/class_teacher_mapping.dart';
import 'package:edusync/services/teacher_attendance_service.dart';
import 'package:edusync/services/teacher_class_service.dart';
import 'package:edusync/services/teacher_leave_service.dart';
import 'package:edusync/services/teacher_message_service.dart';
import 'package:flutter/material.dart';
import '../models/teacher.dart';
import '../models/class_section.dart';
import '../models/leave_request.dart';
import '../services/teacher_service.dart';

class TeacherProvider extends ChangeNotifier {

  late final DioClient _dioClient;
  late final TeacherAttendanceService _attendanceService;
  late final TeacherMessageService _messageService;
  late final TeacherClassService _classService;
  late final TeacherLeaveService _leaveService;
  late final TeacherService _teacherService;

  TeacherProvider(this._dioClient) {
    _attendanceService = TeacherAttendanceService(_dioClient);
    _messageService = TeacherMessageService(_dioClient);
    _classService = TeacherClassService(_dioClient);
    _leaveService = TeacherLeaveService(_dioClient);
    _teacherService = TeacherService(_dioClient);
  }


  Teacher? _profile;
  List<ClassModel> _classes = [];
  List<Section> _sections = [];
  LeaveBalance? _leaveBalance;
  List<LeaveRequest> _leaveRequests = [];
  bool _isLoading = false;
  String? _error;
  List<dynamic> _messages = [];
  List<ClassTeacherMapping> _classMappings = [];


  List<ClassTeacherMapping> get classMappings => _classMappings;
  List<dynamic> get messages => _messages;
  Teacher? get profile => _profile;
  List<ClassModel> get classes => _classes;
  List<Section> get sections => _sections;
  LeaveBalance? get leaveBalance => _leaveBalance;
  List<LeaveRequest> get leaveRequests => _leaveRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _teacherService.getTeacherProfile();
      // if (response['results'] != null && response['results'].isNotEmpty) {
        _profile = Teacher.fromJson(response);
      // }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadClasses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _classService.getClasses();
      // print('Loaded classes: $response');
      _classes = response.map<ClassModel>((json) => ClassModel.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSections(int classId) async {
    try {
      final response = await _classService.getSections(classId);
      _sections = response.map<Section>((json) => Section.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> assignClass(int classId, int sectionId) async {
    if (_profile == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _teacherService.assignClassTeacher(_profile!.id, classId, sectionId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }


  Future<void> loadClassMappings() async {
    _isLoading = true;
    notifyListeners();
    try {
      _classMappings = await _teacherService.getClassTeacherMappings();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMessages() async {
    _isLoading = true;
    notifyListeners();

    try {
      _messages = await _messageService.getTeacherMessages();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(List<int> recipients, String message) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _messageService.sendBulk(recipients, message);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadLeaveBalance() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _leaveService.getLeaveBalance();
      if (response.isNotEmpty) {
        _leaveBalance = LeaveBalance.fromJson(response[0]);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> applyLeave({required String leaveType, required String duration, required DateTime startDate, required DateTime endDate, required String reason, bool isEmergency = false,}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final totalDays = endDate.difference(startDate).inDays + 1;

      await _leaveService.createRequest({
        'leave_type': leaveType,
        'duration': duration,
        'start_date': startDate.toIso8601String().split('T')[0],
        'end_date': endDate.toIso8601String().split('T')[0],
        'total_days': totalDays,
        'reason': reason,
        'is_emergency': isEmergency,
      });


      // Reload leave requests and balance
      await loadLeaveRequests();
      await loadLeaveBalance();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadLeaveRequests() async {
    try {
      final response = await _leaveService.getMyRequests();
      _leaveRequests = response.map<LeaveRequest>((json) => LeaveRequest.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
