// models/class_teacher_mapping.dart
class ClassTeacherMapping {
  final int id;
  final String assignedAt;
  final TeacherDetails teacherDetails;
  final ClassDetails classDetails;
  final SectionDetails sectionDetails;

  ClassTeacherMapping({
    required this.id,
    required this.assignedAt,
    required this.teacherDetails,
    required this.classDetails,
    required this.sectionDetails,
  });

  factory ClassTeacherMapping.fromJson(Map<String, dynamic> json) {
    return ClassTeacherMapping(
      id: json['id'],
      assignedAt: json['assigned_at'] ?? '',
      teacherDetails: TeacherDetails.fromJson(json['teacher_details']),
      classDetails: ClassDetails.fromJson(json['class_details']),
      sectionDetails: SectionDetails.fromJson(json['section_details']),
    );
  }
}

class TeacherDetails {
  final String fullName;
  final String email;
  final bool isActive;

  TeacherDetails({
    required this.fullName,
    required this.email,
    required this.isActive,
  });

  factory TeacherDetails.fromJson(Map<String, dynamic> json) {
    return TeacherDetails(
      fullName: json['full_name'] ?? '',
      email: json['user_details']?['email'] ?? '',
      isActive: json['user_details']?['is_active'] ?? false,
    );
  }
}

class ClassDetails {
  final String name;

  ClassDetails({required this.name});

  factory ClassDetails.fromJson(Map<String, dynamic> json) {
    return ClassDetails(name: json['name'] ?? '');
  }
}

class SectionDetails {
  final String name;

  SectionDetails({required this.name});

  factory SectionDetails.fromJson(Map<String, dynamic> json) {
    return SectionDetails(name: json['name'] ?? '');
  }
}
