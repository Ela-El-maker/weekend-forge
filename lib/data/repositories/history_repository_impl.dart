import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/repositories/i_history_repository.dart';
import '../datasources/history_remote_data_source.dart';

class HistoryRepositoryImpl implements IHistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  HistoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<List<dynamic>>> getHistory() async {
    try {
      final res = await remoteDataSource.getHistory();
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getPatterns() async {
    try {
      final res = await remoteDataSource.getPatterns();
      return Result.success(res);
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }
}
