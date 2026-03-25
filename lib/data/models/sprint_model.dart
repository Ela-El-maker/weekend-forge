import '../../domain/entities/sprint.dart';

class SprintModel extends Sprint {
  const SprintModel({
    required super.id,
    required super.projectId,
    required super.title,
    required super.status,
    required super.createdAt,
  });

  factory SprintModel.fromJson(Map<String, dynamic> json) {
    return SprintModel(
      id: json['id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Untitled Sprint',
      status: json['status'] as String? ?? 'draft',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
