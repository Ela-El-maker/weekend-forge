import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/auth_local_data_source.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/datasources/project_remote_data_source.dart';
import '../../data/datasources/sprint_remote_data_source.dart';

import '../../services/local_storage_service.dart';
import '../../services/background_sync_service.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../data/repositories/sprint_repository_impl.dart';
import '../../data/repositories/vault_repository_impl.dart';
import '../../data/repositories/stage_repository_impl.dart';
import '../../data/repositories/build_log_repository_impl.dart';
import '../../data/repositories/decision_repository_impl.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../data/repositories/ai_repository_impl.dart';

import '../../data/datasources/vault_remote_data_source.dart';
import '../../data/datasources/stage_remote_data_source.dart';
import '../../data/datasources/build_log_remote_data_source.dart';
import '../../data/datasources/decision_remote_data_source.dart';
import '../../data/datasources/history_remote_data_source.dart';
import '../../data/datasources/ai_remote_data_source.dart';

import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_project_repository.dart';
import '../../domain/repositories/i_sprint_repository.dart';
import '../../domain/repositories/i_vault_repository.dart';
import '../../domain/repositories/i_stage_repository.dart';
import '../../domain/repositories/i_build_log_repository.dart';
import '../../domain/repositories/i_decision_repository.dart';
import '../../domain/repositories/i_history_repository.dart';
import '../../domain/repositories/i_ai_repository.dart';

// ─── Core Networking ────────────────────────────────────────────────────────
const _laravelBaseUrl = String.fromEnvironment('LARAVEL_API_URL', defaultValue: 'https://api.weekendforge.app');

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: _laravelBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));
  
  // Inject auth interceptor resolving the cached token from auth repo
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      // We read the token from the local data source directly to avoid circular dependency
      // since AuthRepository depends on Dio.
      final localAuth = ref.read(authLocalDataSourceProvider);
      final token = await localAuth.getToken();
      
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    },
  ));

  return dio;
});

final fastApiDioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: String.fromEnvironment('FASTAPI_URL', defaultValue: 'https://ai.weekendforge.app'),
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 60),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      final localAuth = ref.read(authLocalDataSourceProvider);
      final token = await localAuth.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    },
  ));

  return dio;
});

// ─── Data Sources ───────────────────────────────────────────────────────────

class AuthLocalDataSourceImpl implements IAuthLocalDataSource {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  @override 
  Future<void> cacheToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }
  
  @override 
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
  
  @override 
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }
  
  @override 
  Future<void> cacheUser(Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userJson));
  }
  
  @override 
  Future<Map<String, dynamic>?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}

final authLocalDataSourceProvider = Provider<IAuthLocalDataSource>((ref) {
  return AuthLocalDataSourceImpl();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final backgroundSyncServiceProvider = Provider<BackgroundSyncService>((ref) {
  return BackgroundSyncService(ref.watch(localStorageServiceProvider));
});

final authRemoteDataSourceProvider = Provider<IAuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(dioProvider));
});

final projectRemoteDataSourceProvider = Provider<IProjectRemoteDataSource>((ref) {
  return ProjectRemoteDataSourceImpl(ref.watch(dioProvider));
});

final sprintRemoteDataSourceProvider = Provider<ISprintRemoteDataSource>((ref) {
  return SprintRemoteDataSourceImpl(ref.watch(dioProvider));
});

final vaultRemoteDataSourceProvider = Provider<VaultRemoteDataSource>((ref) {
  return VaultRemoteDataSourceImpl(ref.watch(dioProvider));
});

final stageRemoteDataSourceProvider = Provider<StageRemoteDataSource>((ref) {
  return StageRemoteDataSourceImpl(ref.watch(dioProvider));
});

final buildLogRemoteDataSourceProvider = Provider<BuildLogRemoteDataSource>((ref) {
  return BuildLogRemoteDataSourceImpl(ref.watch(dioProvider));
});

final decisionRemoteDataSourceProvider = Provider<DecisionRemoteDataSource>((ref) {
  return DecisionRemoteDataSourceImpl(ref.watch(dioProvider));
});

final historyRemoteDataSourceProvider = Provider<HistoryRemoteDataSource>((ref) {
  return HistoryRemoteDataSourceImpl(ref.watch(dioProvider));
});

final aiRemoteDataSourceProvider = Provider<AiRemoteDataSource>((ref) {
  return AiRemoteDataSourceImpl(ref.watch(fastApiDioProvider));
});

// ─── Repositories ───────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
  );
});

final projectRepositoryProvider = Provider<IProjectRepository>((ref) {
  return ProjectRepositoryImpl(
    remoteDataSource: ref.watch(projectRemoteDataSourceProvider),
  );
});

final sprintRepositoryProvider = Provider<ISprintRepository>((ref) {
  return SprintRepositoryImpl(
    remoteDataSource: ref.watch(sprintRemoteDataSourceProvider),
  );
});

final vaultRepositoryProvider = Provider<IVaultRepository>((ref) {
  return VaultRepositoryImpl(ref.watch(vaultRemoteDataSourceProvider));
});

final stageRepositoryProvider = Provider<IStageRepository>((ref) {
  return StageRepositoryImpl(ref.watch(stageRemoteDataSourceProvider));
});

final buildLogRepositoryProvider = Provider<IBuildLogRepository>((ref) {
  return BuildLogRepositoryImpl(ref.watch(buildLogRemoteDataSourceProvider));
});

final decisionRepositoryProvider = Provider<IDecisionRepository>((ref) {
  return DecisionRepositoryImpl(ref.watch(decisionRemoteDataSourceProvider));
});

final historyRepositoryProvider = Provider<IHistoryRepository>((ref) {
  return HistoryRepositoryImpl(ref.watch(historyRemoteDataSourceProvider));
});

final aiRepositoryProvider = Provider<IAiRepository>((ref) {
  return AiRepositoryImpl(ref.watch(aiRemoteDataSourceProvider));
});
