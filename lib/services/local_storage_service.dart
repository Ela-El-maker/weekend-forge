import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage service for vault entries and timer state
class LocalStorageService {
  static const String _vaultEntriesKey = 'vault_entries';
  static const String _timerStateKey = 'timer_state';
  static const String _pendingSyncKey = 'pending_sync_queue';

  SharedPreferences? _prefs;

  LocalStorageService();

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    if (_prefs == null) throw StateError('LocalStorageService not initialized');
    return _prefs!;
  }

  // ─── Vault Entries ───────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> loadVaultEntries() async {
    await init();
    final raw = _p.getString(_vaultEntriesKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveVaultEntries(List<Map<String, dynamic>> entries) async {
    await init();
    await _p.setString(_vaultEntriesKey, jsonEncode(entries));
  }

  Future<void> addVaultEntry(Map<String, dynamic> entry) async {
    final entries = await loadVaultEntries();
    entries.insert(0, entry);
    await saveVaultEntries(entries);
    await _enqueueSyncItem('vault_entry_add', entry);
  }

  Future<void> updateVaultEntry(String id, Map<String, dynamic> updated) async {
    final entries = await loadVaultEntries();
    final idx = entries.indexWhere((e) => e['id'] == id);
    if (idx >= 0) {
      entries[idx] = updated;
      await saveVaultEntries(entries);
      await _enqueueSyncItem('vault_entry_update', updated);
    }
  }

  Future<void> deleteVaultEntry(String id) async {
    final entries = await loadVaultEntries();
    entries.removeWhere((e) => e['id'] == id);
    await saveVaultEntries(entries);
    await _enqueueSyncItem('vault_entry_delete', {'id': id});
  }

  // ─── Timer State ─────────────────────────────────────────────────────────────

  Future<TimerState?> loadTimerState() async {
    await init();
    final raw = _p.getString(_timerStateKey);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return TimerState.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTimerState(TimerState state) async {
    await init();
    await _p.setString(_timerStateKey, jsonEncode(state.toMap()));
  }

  Future<void> clearTimerState() async {
    await init();
    await _p.remove(_timerStateKey);
  }

  // ─── Pending Sync Queue ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> loadPendingSyncQueue() async {
    await init();
    final raw = _p.getString(_pendingSyncKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _enqueueSyncItem(
    String action,
    Map<String, dynamic> payload,
  ) async {
    final queue = await loadPendingSyncQueue();
    queue.add({
      'action': action,
      'payload': payload,
      'timestamp': DateTime.now().toIso8601String(),
    });
    await _p.setString(_pendingSyncKey, jsonEncode(queue));
  }

  Future<void> clearSyncQueue() async {
    await init();
    await _p.remove(_pendingSyncKey);
  }

  /// Public method to add a pre-built item to the sync queue.
  /// Used by BackgroundSyncService.queueChange().
  Future<void> addSyncItem(Map<String, dynamic> item) async {
    await init();
    final queue = await loadPendingSyncQueue();
    queue.add(item);
    await _p.setString(_pendingSyncKey, jsonEncode(queue));
  }

  Future<void> removeSyncItem(int index) async {
    final queue = await loadPendingSyncQueue();
    if (index >= 0 && index < queue.length) {
      queue.removeAt(index);
      await _p.setString(_pendingSyncKey, jsonEncode(queue));
    }
  }
}

/// Timer state model for persistence
class TimerState {
  final int focusSecondsRemaining;
  final int sprintMinutesRemaining;
  final bool isRunning;
  final bool isMvpMode;
  final int currentPomodoroCount;
  final int currentStageIndex;
  final String savedAt;

  const TimerState({
    required this.focusSecondsRemaining,
    required this.sprintMinutesRemaining,
    required this.isRunning,
    required this.isMvpMode,
    required this.currentPomodoroCount,
    required this.currentStageIndex,
    required this.savedAt,
  });

  factory TimerState.fromMap(Map<String, dynamic> map) {
    return TimerState(
      focusSecondsRemaining: map['focusSecondsRemaining'] as int? ?? 25 * 60,
      sprintMinutesRemaining: map['sprintMinutesRemaining'] as int? ?? 148,
      isRunning: map['isRunning'] as bool? ?? false,
      isMvpMode: map['isMvpMode'] as bool? ?? false,
      currentPomodoroCount: map['currentPomodoroCount'] as int? ?? 1,
      currentStageIndex: map['currentStageIndex'] as int? ?? 0,
      savedAt: map['savedAt'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() => {
    'focusSecondsRemaining': focusSecondsRemaining,
    'sprintMinutesRemaining': sprintMinutesRemaining,
    'isRunning': isRunning,
    'isMvpMode': isMvpMode,
    'currentPomodoroCount': currentPomodoroCount,
    'currentStageIndex': currentStageIndex,
    'savedAt': savedAt,
  };
}
