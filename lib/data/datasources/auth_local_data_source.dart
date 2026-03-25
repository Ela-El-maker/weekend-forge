abstract class IAuthLocalDataSource {
  Future<void> cacheToken(String token);
  Future<void> clearToken();
  Future<String?> getToken();
  Future<void> cacheUser(Map<String, dynamic> userJson);
  Future<Map<String, dynamic>?> getCachedUser();
}
