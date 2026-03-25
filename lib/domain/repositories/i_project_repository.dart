import '../../core/utils/result.dart';
import '../entities/project.dart';

abstract class IProjectRepository {
  Future<Result<List<Project>>> getProjects();
  Future<Result<Project>> getProject(String id);
  Future<Result<Project>> createProject({
    required String title,
    required String description,
    String? domain,
    int? tier,
    String? mode,
    int? researchDays,
    Map<String, dynamic>? baseline,
  });
}
