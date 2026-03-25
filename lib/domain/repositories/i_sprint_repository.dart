import '../../core/utils/result.dart';
import '../entities/sprint.dart';

abstract class ISprintRepository {
  Future<Result<List<Sprint>>> getSprints(String projectId);
  Future<Result<Sprint>> createSprint(String projectId, String title, String goal);
  Future<Result<Sprint>> updateSprintStatus(String sprintId, String status);
  Future<Result<Sprint>> lockContract(String sprintId);
}
