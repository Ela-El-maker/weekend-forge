/// Stub implementation for web platform — all methods are no-ops
class NotificationServiceImpl {
  Future<void> init() async {}

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {}

  Future<void> cancelAll() async {}
}
