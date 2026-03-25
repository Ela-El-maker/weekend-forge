import 'package:dio/dio.dart';

abstract class DecisionRemoteDataSource {
  Future<List<dynamic>> getDecisions(String sprintId);
  Future<Map<String, dynamic>> addDecision(String sprintId, Map<String, dynamic> data);
}

class DecisionRemoteDataSourceImpl implements DecisionRemoteDataSource {
  final Dio dio;
  DecisionRemoteDataSourceImpl(this.dio);

  @override
  Future<List<dynamic>> getDecisions(String sprintId) async {
    final res = await dio.get('/api/sprints/$sprintId/decisions');
    return res.data['data'] as List<dynamic>? ?? [];
  }

  @override
  Future<Map<String, dynamic>> addDecision(String sprintId, Map<String, dynamic> data) async {
    final res = await dio.post('/api/sprints/$sprintId/decisions', data: data);
    return res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
  }
}
