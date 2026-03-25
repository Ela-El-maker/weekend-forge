/// Pure domain entity representing a Sprint
class Sprint {
  final String id;
  final String projectId;
  final String title;
  final String status; // draft, planning, review, locked, active, completed
  final DateTime createdAt;
  
  const Sprint({
    required this.id,
    required this.projectId,
    required this.title,
    required this.status,
    required this.createdAt,
  });
}
