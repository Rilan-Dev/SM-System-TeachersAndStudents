import 'package:edusync/global/dio_client.dart';
import 'package:flutter/foundation.dart';
import 'package:edusync/services/teacher_leave_service.dart';

class LeaveProvider with ChangeNotifier {

  late final DioClient _dioClient;
  late final TeacherLeaveService _leaveService;


  LeaveProvider(this._dioClient) {
    _leaveService = TeacherLeaveService(_dioClient);
  }

  List<dynamic> _leaveRequests = [];
  Map<String, dynamic> _leaveBalance = {};
  List<dynamic> _substituteTeachers = [];
  bool _isLoading = false;
  String? _error;
  bool _isSubmitting = false;

  List<dynamic> get leaveRequests => _leaveRequests;
  Map<String, dynamic> get leaveBalance => _leaveBalance;
  List<dynamic> get substituteTeachers => _substituteTeachers;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  Future<void> fetchLeaveData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Clear old data
      _leaveRequests = [];
      _leaveBalance = {};
      _substituteTeachers = [];
      await Future.wait([
        _fetchLeaveRequests(),
        // _fetchLeaveBalance(),
        _fetchSubstituteTeachers(),
      ]);
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching leave data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchLeaveRequests() async {
    _leaveRequests = await _leaveService.getMyRequests();
    print('Loaded leave requests: $_leaveRequests');
  }

  Future<void> _fetchLeaveBalance() async {
    _leaveBalance = await _leaveService.getLeaveBalance();
  }

  Future<void> _fetchSubstituteTeachers() async {
    _substituteTeachers = await _leaveService.getSubstituteTeachers();
  }

  Future<void> createLeaveRequest(Map<String, dynamic> leaveData) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _leaveService.createRequest(leaveData);
      await fetchLeaveData();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> updateLeaveRequest(int id, Map<String, dynamic> leaveData) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _leaveService.updateRequest(id, leaveData);
      await fetchLeaveData();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> deleteLeaveRequest(int id) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _leaveService.deleteRequest(id);
      await fetchLeaveData();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}