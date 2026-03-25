import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent build log service — append-only, immutable entries
class BuildLogService {
  static const String _buildLogKey = 'build_log_entries';
  static BuildLogService? _instance;
  static BuildLogService get instance {
    _instance ??= BuildLogService._();
    return _instance!;
  }

  BuildLogService._();

  Future<List<BuildLogEntry>> loadEntries({String? sprintId}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_buildLogKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      final entries = list
          .map(
            (e) => BuildLogEntry.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      if (sprintId != null) {
        return entries.where((e) => e.sprintId == sprintId).toList();
      }
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<BuildLogEntry> addEntry({
    required String sprintId,
    required String stageId,
    required BuildLogEntryType type,
    required String content,
    String? stageName,
  }) async {
    final entry = BuildLogEntry(
      id: 'bl_${DateTime.now().millisecondsSinceEpoch}',
      sprintId: sprintId,
      stageId: stageId,
      type: type,
      content: content,
      stageName: stageName ?? '',
      timestamp: DateTime.now(),
    );
    final entries = await loadEntries();
    entries.add(entry);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _buildLogKey,
      jsonEncode(entries.map((e) => e.toMap()).toList()),
    );
    return entry;
  }

  Future<void> clearForSprint(String sprintId) async {
    final entries = await loadEntries();
    final filtered = entries.where((e) => e.sprintId != sprintId).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _buildLogKey,
      jsonEncode(filtered.map((e) => e.toMap()).toList()),
    );
  }
}

enum BuildLogEntryType {
  milestone,
  decision,
  blocker,
  note,
  stageComplete,
  scopeChange,
}

extension BuildLogEntryTypeLabel on BuildLogEntryType {
  String get label {
    switch (this) {
      case BuildLogEntryType.milestone:
        return 'MILESTONE';
      case BuildLogEntryType.decision:
        return 'DECISION';
      case BuildLogEntryType.blocker:
        return 'BLOCKER';
      case BuildLogEntryType.note:
        return 'NOTE';
      case BuildLogEntryType.stageComplete:
        return 'STAGE_DONE';
      case BuildLogEntryType.scopeChange:
        return 'SCOPE_CHG';
    }
  }

  static BuildLogEntryType fromString(String s) {
    switch (s) {
      case 'MILESTONE':
        return BuildLogEntryType.milestone;
      case 'DECISION':
        return BuildLogEntryType.decision;
      case 'BLOCKER':
        return BuildLogEntryType.blocker;
      case 'STAGE_DONE':
        return BuildLogEntryType.stageComplete;
      case 'SCOPE_CHG':
        return BuildLogEntryType.scopeChange;
      default:
        return BuildLogEntryType.note;
    }
  }
}

class BuildLogEntry {
  final String id;
  final String sprintId;
  final String stageId;
  final BuildLogEntryType type;
  final String content;
  final String stageName;
  final DateTime timestamp;

  const BuildLogEntry({
    required this.id,
    required this.sprintId,
    required this.stageId,
    required this.type,
    required this.content,
    required this.stageName,
    required this.timestamp,
  });

  factory BuildLogEntry.fromMap(Map<String, dynamic> map) => BuildLogEntry(
    id: map['id'] as String? ?? '',
    sprintId: map['sprintId'] as String? ?? '',
    stageId: map['stageId'] as String? ?? '',
    type: BuildLogEntryTypeLabel.fromString(map['type'] as String? ?? 'NOTE'),
    content: map['content'] as String? ?? '',
    stageName: map['stageName'] as String? ?? '',
    timestamp:
        DateTime.tryParse(map['timestamp'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'sprintId': sprintId,
    'stageId': stageId,
    'type': type.label,
    'content': content,
    'stageName': stageName,
    'timestamp': timestamp.toIso8601String(),
  };
}

/// Decision log service — append-only
class DecisionLogService {
  static const String _decisionLogKey = 'decision_log_entries';
  static DecisionLogService? _instance;
  static DecisionLogService get instance {
    _instance ??= DecisionLogService._();
    return _instance!;
  }

  DecisionLogService._();

  Future<List<DecisionEntry>> loadEntries({String? sprintId}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_decisionLogKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      final entries = list
          .map(
            (e) => DecisionEntry.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
      if (sprintId != null) {
        return entries.where((e) => e.sprintId == sprintId).toList();
      }
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<DecisionEntry> addEntry({
    required String sprintId,
    required DecisionEntryType type,
    required String title,
    required String content,
    String? reason,
    String? tradeoff,
    String? revisitCondition,
  }) async {
    final entry = DecisionEntry(
      id: 'dec_${DateTime.now().millisecondsSinceEpoch}',
      sprintId: sprintId,
      type: type,
      title: title,
      content: content,
      reason: reason ?? '',
      tradeoff: tradeoff ?? '',
      revisitCondition: revisitCondition ?? '',
      timestamp: DateTime.now(),
    );
    final entries = await loadEntries();
    entries.add(entry);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _decisionLogKey,
      jsonEncode(entries.map((e) => e.toMap()).toList()),
    );
    return entry;
  }
}

enum DecisionEntryType { decision, abandoned, technicalChoice }

extension DecisionEntryTypeLabel on DecisionEntryType {
  String get label {
    switch (this) {
      case DecisionEntryType.decision:
        return 'Decision';
      case DecisionEntryType.abandoned:
        return 'Abandoned';
      case DecisionEntryType.technicalChoice:
        return 'Tech Choice';
    }
  }

  static DecisionEntryType fromString(String s) {
    switch (s) {
      case 'Abandoned':
        return DecisionEntryType.abandoned;
      case 'Tech Choice':
        return DecisionEntryType.technicalChoice;
      default:
        return DecisionEntryType.decision;
    }
  }
}

class DecisionEntry {
  final String id;
  final String sprintId;
  final DecisionEntryType type;
  final String title;
  final String content;
  final String reason;
  final String tradeoff;
  final String revisitCondition;
  final DateTime timestamp;

  const DecisionEntry({
    required this.id,
    required this.sprintId,
    required this.type,
    required this.title,
    required this.content,
    required this.reason,
    required this.tradeoff,
    required this.revisitCondition,
    required this.timestamp,
  });

  factory DecisionEntry.fromMap(Map<String, dynamic> map) => DecisionEntry(
    id: map['id'] as String? ?? '',
    sprintId: map['sprintId'] as String? ?? '',
    type: DecisionEntryTypeLabel.fromString(
      map['type'] as String? ?? 'Decision',
    ),
    title: map['title'] as String? ?? '',
    content: map['content'] as String? ?? '',
    reason: map['reason'] as String? ?? '',
    tradeoff: map['tradeoff'] as String? ?? '',
    revisitCondition: map['revisitCondition'] as String? ?? '',
    timestamp:
        DateTime.tryParse(map['timestamp'] as String? ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'sprintId': sprintId,
    'type': type.label,
    'title': title,
    'content': content,
    'reason': reason,
    'tradeoff': tradeoff,
    'revisitCondition': revisitCondition,
    'timestamp': timestamp.toIso8601String(),
  };
}
