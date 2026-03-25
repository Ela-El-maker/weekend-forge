import 'package:dio/dio.dart';
import '../models/project_model.dart';

abstract class IProjectRemoteDataSource {
  Future<List<ProjectModel>> getProjects();
  Future<ProjectModel> getProject(String id);
  Future<ProjectModel> createProject({
    required String title,
    required String description,
    String? domain,
    int? tier,
    String? mode,
    int? researchDays,
    Map<String, dynamic>? baseline,
  });
}

class ProjectRemoteDataSourceImpl implements IProjectRemoteDataSource {
  final Dio dio;

  ProjectRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ProjectModel>> getProjects() async {
    final res = await dio.get('/api/projects');
    final dataList = res.data['data'] as List<dynamic>? ?? [];
    return dataList.map((e) => ProjectModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ProjectModel> getProject(String id) async {
    final res = await dio.get('/api/projects/$id');
    final dataMap = res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
    return ProjectModel.fromJson(dataMap);
  }

  @override
  Future<ProjectModel> createProject({
    required String title,
    required String description,
    String? domain,
    int? tier,
    String? mode,
    int? researchDays,
    Map<String, dynamic>? baseline,
  }) async {
    final reqData = {
      'title': title,
      'description': description,
      if (domain != null) 'domain': domain,
      if (tier != null) 'tier': tier,
      if (mode != null) 'mode': mode,
      if (researchDays != null) 'research_days': researchDays,
      if (baseline != null) 'baseline': baseline,
    };
    final res = await dio.post('/api/projects', data: reqData);
    final dataMap = res.data['data'] as Map<String, dynamic>? ?? res.data as Map<String, dynamic>;
    return ProjectModel.fromJson(dataMap);
  }
}
