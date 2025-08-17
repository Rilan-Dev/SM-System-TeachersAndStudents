import 'user.dart';
import 'teacher.dart';

class LeaveRequest {
  final int id;
  final Teacher? teacherDetails;
  final String leaveType;
  final String duration;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final String reason;
  final String status;
  final DateTime appliedDate;
  final DateTime? reviewedDate;
  final String? reviewComments;
  final bool isEmergency;
  final DateTime createdAt;

  LeaveRequest({
    required this.id,
    this.teacherDetails,
    required this.leaveType,
    required this.duration,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    required this.appliedDate,
    this.reviewedDate,
    this.reviewComments,
    required this.isEmergency,
    required this.createdAt,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    return LeaveRequest(
      id: json['id'] ?? 0,
      teacherDetails: json['teacher_details'] != null 
          ? Teacher.fromJson(json['teacher_details']) 
          : null,
      leaveType: json['leave_type'] ?? '',
      duration: json['duration'] ?? '',
      startDate: DateTime.parse(json['start_date'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['end_date'] ?? DateTime.now().toIso8601String()),
      totalDays: json['total_days'] ?? 0,
      reason: json['reason'] ?? '',
      status: json['status'] ?? 'pending',
      appliedDate: DateTime.parse(json['applied_date'] ?? DateTime.now().toIso8601String()),
      reviewedDate: json['reviewed_date'] != null 
          ? DateTime.parse(json['reviewed_date']) 
          : null,
      reviewComments: json['review_comments'],
      isEmergency: json['is_emergency'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_details': teacherDetails?.toJson(),
      'leave_type': leaveType,
      'duration': duration,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'total_days': totalDays,
      'reason': reason,
      'status': status,
      'applied_date': appliedDate.toIso8601String(),
      'reviewed_date': reviewedDate?.toIso8601String(),
      'review_comments': reviewComments,
      'is_emergency': isEmergency,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class LeaveBalance {
  final int id;
  final Teacher? teacherDetails;
  final int sickLeaveTotal;
  final int sickLeaveUsed;
  final int casualLeaveTotal;
  final int casualLeaveUsed;
  final int vacationLeaveTotal;
  final int vacationLeaveUsed;
  final DateTime createdAt;

  LeaveBalance({
    required this.id,
    this.teacherDetails,
    required this.sickLeaveTotal,
    required this.sickLeaveUsed,
    required this.casualLeaveTotal,
    required this.casualLeaveUsed,
    required this.vacationLeaveTotal,
    required this.vacationLeaveUsed,
    required this.createdAt,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      id: json['id'] ?? 0,
      teacherDetails: json['teacher_details'] != null 
          ? Teacher.fromJson(json['teacher_details']) 
          : null,
      sickLeaveTotal: json['sick_leave_total'] ?? 0,
      sickLeaveUsed: json['sick_leave_used'] ?? 0,
      casualLeaveTotal: json['casual_leave_total'] ?? 0,
      casualLeaveUsed: json['casual_leave_used'] ?? 0,
      vacationLeaveTotal: json['vacation_leave_total'] ?? 0,
      vacationLeaveUsed: json['vacation_leave_used'] ?? 0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  int get sickLeaveRemaining => sickLeaveTotal - sickLeaveUsed;
  int get casualLeaveRemaining => casualLeaveTotal - casualLeaveUsed;
  int get vacationLeaveRemaining => vacationLeaveTotal - vacationLeaveUsed;
}
