import 'user.dart';

class Teacher {
  final int id;
  final User userDetails;
  final String fullName;
  final String phoneNumber;
  final String fatherOrHusbandName;
  final String fatherOrHusbandPhone;
  final DateTime createdAt;

  Teacher({
    required this.id,
    required this.userDetails,
    required this.fullName,
    required this.phoneNumber,
    required this.fatherOrHusbandName,
    required this.fatherOrHusbandPhone,
    required this.createdAt,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'] ?? 0,
      userDetails: User.fromJson(json['user_details'] ?? {}),
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      fatherOrHusbandName: json['father_or_husband_name'] ?? '',
      fatherOrHusbandPhone: json['father_or_husband_phone'] ?? '',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_details': userDetails.toJson(),
      'full_name': fullName,
      'phone_number': phoneNumber,
      'father_or_husband_name': fatherOrHusbandName,
      'father_or_husband_phone': fatherOrHusbandPhone,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
