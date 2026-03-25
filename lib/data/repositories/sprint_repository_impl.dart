import 'package:dio/dio.dart';
import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/sprint.dart';
import '../../domain/repositories/i_sprint_repository.dart';
import '../datasources/sprint_remote_data_source.dart';

class SprintRepositoryImpl implements ISprintRepository {
  final ISprintRemoteDataSource remoteDataSource;

  SprintRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<List<Sprint>>> getSprints(String projectId) async {
    try {
      final sprints = await remoteDataSource.getSprints(projectId);
      return Result.success(sprints);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Sprint>> createSprint(String projectId, String title, String goal) async {
    try {
      final sprint = await remoteDataSource.createSprint(projectId, title, goal);
      return Result.success(sprint);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Sprint>> updateSprintStatus(String sprintId, String status) async {
    try {
      final sprint = await remoteDataSource.updateSprintStatus(sprintId, status);
      return Result.success(sprint);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Sprint>> lockContract(String sprintId) async {
    try {
      final sprint = await remoteDataSource.lockContract(sprintId);
      return Result.success(sprint);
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
