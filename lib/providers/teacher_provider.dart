import 'package:flutter/material.dart';
import '../models/teacher.dart';
import '../models/class_section.dart';
import '../models/leave_request.dart';
import '../services/api_service.dart';

class TeacherProvider extends ChangeNotifier {
  final ApiService _apiService;
  
  Teacher? _profile;
  List<ClassModel> _classes = [];
  List<Section> _sections = [];
  LeaveBalance? _leaveBalance;
  List<LeaveRequest> _leaveRequests = [];
  bool _isLoading = false;
  String? _error;

  TeacherProvider(this._apiService);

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
      final response = await _apiService.getTeacherProfile();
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
      final response = await _apiService.getClasses();
      print('Loaded classes: $response');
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
      final response = await _apiService.getSections(classId);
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
      await _apiService.assignClassTeacher(_profile!.id, classId, sectionId);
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

  Future<bool> sendMessage(List<int> recipients, String message) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.sendBulkMessage(recipients, message);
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
      final response = await _apiService.getLeaveBalance();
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

  Future<bool> applyLeave({
    required String leaveType,
    required String duration,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    bool isEmergency = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final totalDays = endDate.difference(startDate).inDays + 1;
      
      await _apiService.applyLeave(
        leaveType: leaveType,
        duration: duration,
        startDate: startDate.toIso8601String().split('T')[0],
        endDate: endDate.toIso8601String().split('T')[0],
        totalDays: totalDays,
        reason: reason,
        isEmergency: isEmergency,
      );
      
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
      final response = await _apiService.getMyLeaveRequests();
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
