import '../../domain/entities/project.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    required super.description,
    super.domain,
    super.tier,
    super.mode,
    super.researchDays,
    super.baseline,
    required super.createdAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'Untitled Project',
      description: json['description'] as String? ?? '',
      domain: json['domain'] as String?,
      tier: int.tryParse(json['tier']?.toString() ?? ''),
      mode: json['mode'] as String?,
      researchDays: int.tryParse(json['research_days']?.toString() ?? ''),
      baseline: json['baseline'] as Map<String, dynamic>?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'domain': domain,
      'tier': tier,
      'mode': mode,
      'research_days': researchDays,
      'baseline': baseline,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
