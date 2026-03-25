import 'package:dio/dio.dart';
import '../models/sprint_model.dart';

abstract class ISprintRemoteDataSource {
  Future<List<SprintModel>> getSprints(String projectId);
  Future<SprintModel> createSprint(String projectId, String title, String goal);
  Future<SprintModel> updateSprintStatus(String sprintId, String status);
  Future<SprintModel> lockContract(String sprintId);
}

class SprintRemoteDataSourceImpl implements ISprintRemoteDataSource {
  final Dio dio;

  SprintRemoteDataSourceImpl(this.dio);

  @override
  Future<List<SprintModel>> getSprints(String projectId) async {
    final res = await dio.get('/api/projects/$projectId/sprints');
    final dataList = res.data['data'] as List<dynamic>? ?? [];
    return dataList.map((e) => SprintModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<SprintModel> createSprint(String projectId, String title, String goal) async {
    final res = await dio.post(
      '/api/projects/$projectId/sprints',
      data: {'title': title, 'goal': goal},
    );
    final dataMap = res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
    return SprintModel.fromJson(dataMap);
  }

  @override
  Future<SprintModel> updateSprintStatus(String sprintId, String status) async {
    final res = await dio.patch(
      '/api/sprints/$sprintId/status',
      data: {'status': status},
    );
    final dataMap = res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
    return SprintModel.fromJson(dataMap);
  }

  @override
  Future<SprintModel> lockContract(String sprintId) async {
    final res = await dio.post('/api/sprints/$sprintId/contract/lock');
    final dataMap = res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
    return SprintModel.fromJson(dataMap);
  }
}
