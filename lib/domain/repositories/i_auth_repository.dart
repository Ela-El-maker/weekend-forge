import '../../core/utils/result.dart';
import '../entities/user.dart';

abstract class IAuthRepository {
  Future<Result<User>> login({required String email, required String password});
  Future<Result<User>> register({required String name, required String email, required String password});
  Future<void> logout();
  Future<Result<User>> getMe();
  
  bool get isAuthenticated;
  Future<void> init();
  Future<Result<Map<String, dynamic>>> updatePreferences(Map<String, dynamic> prefs);
}
