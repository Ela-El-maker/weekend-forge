import 'package:dio/dio.dart';

abstract class HistoryRemoteDataSource {
  Future<List<dynamic>> getHistory();
  Future<Map<String, dynamic>> getPatterns();
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final Dio dio;
  HistoryRemoteDataSourceImpl(this.dio);

  @override
  Future<List<dynamic>> getHistory() async {
    final res = await dio.get('/api/users/me/history');
    return res.data['data'] as List<dynamic>? ?? [];
  }

  @override
  Future<Map<String, dynamic>> getPatterns() async {
    final res = await dio.get('/api/users/me/patterns');
    return res.data as Map<String, dynamic>;
  }
}
