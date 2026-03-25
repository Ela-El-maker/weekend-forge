import 'package:dio/dio.dart';
import '../../core/error/failures.dart';
import '../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final IAuthRemoteDataSource remoteDataSource;
  final IAuthLocalDataSource localDataSource;
  String? _cachedToken;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  bool get isAuthenticated => _cachedToken != null && _cachedToken!.isNotEmpty;

  @override
  Future<void> init() async {
    _cachedToken = await localDataSource.getToken();
  }

  @override
  Future<Result<User>> getMe() async {
    try {
      final userModel = await remoteDataSource.getMe();
      await localDataSource.cacheUser(userModel.toJson());
      return Result.success(userModel);
    } on DioException catch (e) {
      if (!isAuthenticated) return Result.failure(const ServerFailure('Not authenticated'));
      // fallback to cache
      final cached = await localDataSource.getCachedUser();
      if (cached != null) {
        return Result.success(UserModel.fromJson(cached));
      }
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<User>> login({required String email, required String password}) async {
    try {
      final userModel = await remoteDataSource.login(email, password);
      // In a real implementation the token should be extracted and separated.
      // Since ApiService is managing interceptors globally, we'll coordinate that at the top level.
      await localDataSource.cacheUser(userModel.toJson());
      return Result.success(userModel);
    } on DioException catch (e) {
      return Result.failure(ServerFailure(_extractDioError(e)));
    } catch (e) {
      return Result.failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (_) {
      // ignore
    } finally {
      _cachedToken = null;
      await localDataSource.clearToken();
    }
  }

  @override
  Future<Result<User>> register({required String name, required String email, required String password}) async {
    try {
      final userModel = await remoteDataSource.register(name, email, password);
      await localDataSource.cacheUser(userModel.toJson());
      return Result.success(userModel);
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

  @override
  Future<Result<Map<String, dynamic>>> updatePreferences(Map<String, dynamic> prefs) async {
    try {
      final res = await remoteDataSource.updatePreferences(prefs);
      return Result.success(res);
    } catch (e) {
      if (e is DioException) return Result.failure(ServerFailure(_extractDioError(e)));
      return Result.failure(ServerFailure(e.toString()));
    }
  }
}
