import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/repositories/i_ai_repository.dart';
import '../datasources/ai_remote_data_source.dart';

class AiRepositoryImpl implements IAiRepository {
  final AiRemoteDataSource remoteDataSource;

  AiRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<Map<String, dynamic>>> synthesize(Map<String, dynamic> data) async {
    try {
      final res = await remoteDataSource.synthesize(data);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> reflect(Map<String, dynamic> data) async {
    try {
      final res = await remoteDataSource.reflect(data);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> evaluateJudgement(Map<String, dynamic> data) async {
    try {
      final res = await remoteDataSource.evaluateJudgement(data);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> generateJudgementQuestions(Map<String, dynamic> data) async {
    try {
      final res = await remoteDataSource.generateJudgementQuestions(data);
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }
}
