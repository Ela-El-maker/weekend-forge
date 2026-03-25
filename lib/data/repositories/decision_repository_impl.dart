import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/repositories/i_decision_repository.dart';
import '../datasources/decision_remote_data_source.dart';

class DecisionRepositoryImpl implements IDecisionRepository {
  final DecisionRemoteDataSource remoteDataSource;

  DecisionRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<List<dynamic>>> getDecisions(String sprintId) async {
    try {
      final res = await remoteDataSource.getDecisions(sprintId);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> addDecision(String sprintId, Map<String, dynamic> data) async {
    try {
      final res = await remoteDataSource.addDecision(sprintId, data);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }
}
