import '../../core/utils/result.dart';

abstract class IHistoryRepository {
  Future<Result<List<dynamic>>> getHistory();
  Future<Result<Map<String, dynamic>>> getPatterns();
}
