class ClassModel {
  final int id;
  final int classId;
  final String name;
  final List<Section> sections;
  final DateTime createdAt;

  ClassModel({
    required this.id,
    required this.classId,
    required this.name,
    required this.sections,
    required this.createdAt,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      classId: int.tryParse(json['class_id'].toString()) ?? 0,
      name: json['name'] ?? '',
      sections: (json['sections'] as List<dynamic>?)
          ?.map((section) => Section.fromJson(section))
          .toList() ?? [],
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classId': classId,
      'name': name,
      'sections': sections.map((section) => section.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ClassModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Section {
  final int id;
  final String name;
  final int classId;
  final DateTime createdAt;

  Section({
    required this.id,
    required this.name,
    required this.classId,
    required this.createdAt,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      classId: json['class_id'] ?? 0,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'class_id': classId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Section &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;
}