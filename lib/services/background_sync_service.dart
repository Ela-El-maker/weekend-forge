import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import './local_storage_service.dart';

/// Background sync service — watches connectivity and flushes pending queue to Laravel
class BackgroundSyncService {
  static const String _laravelBaseUrl = String.fromEnvironment(
    'LARAVEL_API_URL',
    defaultValue: 'https://api.weekendforge.app',
  );

  final LocalStorageService localStorageService;
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _laravelBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isSyncing = false;
  bool _isOnline = false;

  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatus => _syncStatusController.stream;

  BackgroundSyncService(this.localStorageService);

  Future<void> init() async {
    // Check initial connectivity
    final results = await Connectivity().checkConnectivity();
    _isOnline = _hasConnection(results);

    // Listen for connectivity changes
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = _hasConnection(results);

      if (!wasOnline && _isOnline) {
        // Just came back online — flush queue
        _syncStatusController.add(SyncStatus.reconnected);
        _flushQueue();
      } else if (wasOnline && !_isOnline) {
        _syncStatusController.add(SyncStatus.offline);
      }
    });

    // Attempt initial sync if online
    if (_isOnline) {
      _flushQueue();
    }
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any(
      (r) =>
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.ethernet,
    );
  }

  bool get isOnline => _isOnline;

  /// Queue a change locally to be synced when connection returns.
  /// [action] — e.g. 'vault_entry_add', 'decision_add', 'build_log_add'
  /// [payload] — the data to sync
  Future<void> queueChange(String action, Map<String, dynamic> payload) async {
    await localStorageService.addSyncItem({
      'action': action,
      'payload': payload,
      'queuedAt': DateTime.now().toIso8601String(),
    });
    if (_isOnline) {
      await _flushQueue();
    } else {
      _syncStatusController.add(SyncStatus.offline);
    }
  }

  Future<void> _flushQueue() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _syncStatusController.add(SyncStatus.syncing);

    try {
      final queue = await localStorageService.loadPendingSyncQueue();
      if (queue.isEmpty) {
        _syncStatusController.add(SyncStatus.synced);
        _isSyncing = false;
        return;
      }

      final List<int> successIndices = [];

      for (int i = 0; i < queue.length; i++) {
        final item = queue[i];
        final success = await _syncItem(item);
        if (success) successIndices.add(i);
      }

      // Remove synced items in reverse order to preserve indices
      for (final idx in successIndices.reversed) {
        await localStorageService.removeSyncItem(idx);
      }

      final remaining = queue.length - successIndices.length;
      _syncStatusController.add(
        remaining == 0 ? SyncStatus.synced : SyncStatus.partialSync,
      );
    } catch (_) {
      _syncStatusController.add(SyncStatus.error);
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _syncItem(Map<String, dynamic> item) async {
    try {
      final action = item['action'] as String;
      final payload = item['payload'] as Map<String, dynamic>;

      switch (action) {
        case 'vault_entry_add':
          await _dio.post('/api/vault/entries', data: payload);
          return true;
        case 'vault_entry_update':
          final id = payload['id'];
          await _dio.put('/api/vault/entries/$id', data: payload);
          return true;
        case 'vault_entry_delete':
          final id = payload['id'];
          await _dio.delete('/api/vault/entries/$id');
          return true;
        case 'timer_state':
          await _dio.post('/api/sprint/timer', data: payload);
          return true;
        case 'decision_add':
          await _dio.post('/api/decisions', data: payload);
          return true;
        case 'build_log_add':
          await _dio.post('/api/build-log', data: payload);
          return true;
        default:
          return true; // Unknown action — discard
      }
    } on DioException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Manually trigger a sync attempt
  Future<void> syncNow() async {
    if (_isOnline) {
      await _flushQueue();
    } else {
      _syncStatusController.add(SyncStatus.offline);
    }
  }

  void dispose() {
    _connectivitySub?.cancel();
    _syncStatusController.close();
  }
}

enum SyncStatus {
  idle,
  syncing,
  synced,
  offline,
  reconnected,
  partialSync,
  error,
}

extension SyncStatusLabel on SyncStatus {
  String get label {
    switch (this) {
      case SyncStatus.idle:
        return 'IDLE';
      case SyncStatus.syncing:
        return 'SYNCING...';
      case SyncStatus.synced:
        return 'SYNCED';
      case SyncStatus.offline:
        return 'OFFLINE';
      case SyncStatus.reconnected:
        return 'RECONNECTED';
      case SyncStatus.partialSync:
        return 'PARTIAL_SYNC';
      case SyncStatus.error:
        return 'SYNC_ERR';
    }
  }

  bool get isOnline =>
      this == SyncStatus.synced ||
      this == SyncStatus.syncing ||
      this == SyncStatus.reconnected ||
      this == SyncStatus.partialSync;
}