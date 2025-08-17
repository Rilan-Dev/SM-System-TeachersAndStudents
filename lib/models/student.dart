import 'user.dart';

class Student {
  final int id;
  final User userDetails;
  final String fullName;
  final String rollNumber;
  final String fatherName;
  final String fatherPhone;
  final String? phoneNumber;
  final int classId;
  final int sectionId;
  final String? className;
  final String? sectionName;
  final DateTime createdAt;

  Student({
    required this.id,
    required this.userDetails,
    required this.fullName,
    required this.rollNumber,
    required this.fatherName,
    required this.fatherPhone,
    this.phoneNumber,
    required this.classId,
    required this.sectionId,
    this.className,
    this.sectionName,
    required this.createdAt,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] ?? 0,
      userDetails: User.fromJson(json['user_details'] ?? {}),
      fullName: json['full_name'] ?? '',
      rollNumber: json['roll_number'] ?? '',
      fatherName: json['father_name'] ?? '',
      fatherPhone: json['father_phone'] ?? '',
      phoneNumber: json['phone_number'],
      classId: json['class_id'] ?? 0,
      sectionId: json['section_id'] ?? 0,
      className: json['class_details']?['name'],
      sectionName: json['section_details']?['name'],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_details': userDetails.toJson(),
      'full_name': fullName,
      'roll_number': rollNumber,
      'father_name': fatherName,
      'father_phone': fatherPhone,
      'phone_number': phoneNumber,
      'class_id': classId,
      'section_id': sectionId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
