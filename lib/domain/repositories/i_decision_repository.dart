import '../../core/utils/result.dart';

abstract class IDecisionRepository {
  Future<Result<List<dynamic>>> getDecisions(String sprintId);
  Future<Result<Map<String, dynamic>>> addDecision(String sprintId, Map<String, dynamic> data);
}
