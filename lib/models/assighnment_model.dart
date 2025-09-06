// models/assignment.dart
class Assignment {
  final int id;
  final String title;
  final String description;
  final String dueDate;
  final int classId;
  final int sectionId;

  Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.classId,
    required this.sectionId,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dueDate: json['due_date'],
      classId: json['class_id'],
      sectionId: json['section_id'],
    );
  }
}
