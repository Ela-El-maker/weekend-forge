/// Pure domain entity representing a Project
class Project {
  final String id;
  final String title;
  final String description;
  final String? domain;
  final int? tier;
  final String? mode;
  final int? researchDays;
  final Map<String, dynamic>? baseline;
  final DateTime createdAt;

  const Project({
    required this.id,
    required this.title,
    required this.description,
    this.domain,
    this.tier,
    this.mode,
    this.researchDays,
    this.baseline,
    required this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Project &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
