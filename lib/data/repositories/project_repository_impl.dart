import 'package:dio/dio.dart';
import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/i_project_repository.dart';
import '../datasources/project_remote_data_source.dart';

class ProjectRepositoryImpl implements IProjectRepository {
  final IProjectRemoteDataSource remoteDataSource;

  ProjectRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<List<Project>>> getProjects() async {
    try {
      final projects = await remoteDataSource.getProjects();
      return Result.success(projects);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Project>> getProject(String id) async {
    try {
      final project = await remoteDataSource.getProject(id);
      return Result.success(project);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Project>> createProject({
    required String title,
    required String description,
    String? domain,
    int? tier,
    String? mode,
    int? researchDays,
    Map<String, dynamic>? baseline,
  }) async {
    try {
      final project = await remoteDataSource.createProject(
        title: title,
        description: description,
        domain: domain,
        tier: tier,
        mode: mode,
        researchDays: researchDays,
        baseline: baseline,
      );
      return Result.success(project);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  String _extractDioError(DioException e) {
    try {
      final data = e.response?.data;
      if (data is Map) {
         return data['message'] as String? ?? data['error'] as String? ?? 'Request failed';
      }
    } catch (_) {}
    return e.message ?? 'Network error';
  }
}
