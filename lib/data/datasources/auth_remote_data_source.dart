import '../models/user_model.dart';
import 'package:dio/dio.dart';

abstract class IAuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(String name, String email, String password);
  Future<void> logout();
  Future<UserModel> getMe();
  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> prefs);
}

class AuthRemoteDataSourceImpl implements IAuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<UserModel> login(String email, String password) async {
    final res = await dio.post(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    return UserModel.fromJson(res.data['user'] as Map<String, dynamic>);
  }

  @override
  Future<UserModel> register(String name, String email, String password) async {
    final res = await dio.post(
      '/api/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
    return UserModel.fromJson(res.data['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    await dio.post('/api/auth/logout');
  }

  @override
  Future<UserModel> getMe() async {
    final res = await dio.get('/api/auth/me');
    final userMap = res.data['user'] as Map<String, dynamic>? ?? 
                    res.data as Map<String, dynamic>;
    return UserModel.fromJson(userMap);
  }

  @override
  Future<Map<String, dynamic>> updatePreferences(Map<String, dynamic> prefs) async {
    final res = await dio.patch('/api/auth/preferences', data: prefs);
    return res.data as Map<String, dynamic>;
  }
}
