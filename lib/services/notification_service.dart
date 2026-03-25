import 'package:flutter/foundation.dart';

// Conditional import: only load flutter_local_notifications on non-web
import 'notification_service_stub.dart'
    if (dart.library.io) 'notification_service_io.dart';

export 'notification_service_stub.dart'
    if (dart.library.io) 'notification_service_io.dart';

/// Notification IDs
class NotificationIds {
  static const int stageDeadlineWarning = 1001;
  static const int sprintStartReminder = 1002;
  static const int synthesisReady = 1003;
  static const int breakCountdown = 1004;
  static const int sprintTimeWarning = 1005;
}

/// Notification service facade — delegates to platform-specific impl
class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance {
    _instance ??= NotificationService._();
    return _instance!;
  }

  NotificationService._();

  final _impl = NotificationServiceImpl();

  Future<void> init() async {
    if (kIsWeb) return;
    await _impl.init();
  }

  /// Show a 15-minute stage deadline warning
  Future<void> showStageDeadlineWarning(String stageName) async {
    if (kIsWeb) return;
    await _impl.showNotification(
      id: NotificationIds.stageDeadlineWarning,
      title: '⚠ STAGE DEADLINE: 15 MIN',
      body: '$stageName — 15 minutes remaining. Push or cut scope.',
    );
  }

  /// Show sprint start reminder
  Future<void> showSprintStartReminder(String projectName) async {
    if (kIsWeb) return;
    await _impl.showNotification(
      id: NotificationIds.sprintStartReminder,
      title: '> SPRINT_START_REMINDER',
      body: '$projectName sprint begins soon. Vault locked. Ready to execute.',
    );
  }

  /// Show synthesis ready alert
  Future<void> showSynthesisReady() async {
    if (kIsWeb) return;
    await _impl.showNotification(
      id: NotificationIds.synthesisReady,
      title: '✓ SYNTHESIS_READY',
      body: 'AI synthesis complete. Sprint contract ready for review.',
    );
  }

  /// Show break mode countdown notification
  Future<void> showBreakCountdown(int minutesLeft) async {
    if (kIsWeb) return;
    await _impl.showNotification(
      id: NotificationIds.breakCountdown,
      title: '[BREAK_MODE] ${minutesLeft}m remaining',
      body: minutesLeft <= 1
          ? 'Break ending. Prepare to resume focus.'
          : 'Break in progress. Step away from the screen.',
    );
  }

  /// Show sprint time warning (generic)
  Future<void> showSprintTimeWarning(int minutesLeft) async {
    if (kIsWeb) return;
    await _impl.showNotification(
      id: NotificationIds.sprintTimeWarning,
      title: '⚠ SPRINT: ${minutesLeft}m LEFT',
      body: minutesLeft <= 30
          ? 'MVP mode active. Cut to essentials only.'
          : 'Sprint time running low. Prioritize remaining stages.',
    );
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _impl.cancelAll();
  }
}