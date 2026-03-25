import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for tracking daily streaks, sprint counts, and local leaderboard
class StatsService {
  static const String _streakKey = 'daily_streak';
  static const String _lastActiveKey = 'last_active_date';
  static const String _totalSprintsKey = 'total_completed_sprints';
  static const String _leaderboardKey = 'local_leaderboard';
  static const String _phaseCompletionsKey = 'phase_completions';

  static StatsService? _instance;

  StatsService._();

  static StatsService get instance {
    _instance ??= StatsService._();
    return _instance!;
  }

  // ─── Streak ──────────────────────────────────────────────────────────────────

  Future<int> getDailyStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final streak = prefs.getInt(_streakKey) ?? 0;
    final lastActive = prefs.getString(_lastActiveKey);
    if (lastActive == null) return 0;

    final lastDate = DateTime.tryParse(lastActive);
    if (lastDate == null) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(lastDate.year, lastDate.month, lastDate.day);
    final diff = today.difference(last).inDays;

    if (diff == 0) return streak; // Same day, streak intact
    if (diff == 1) return streak; // Yesterday, streak still valid
    // More than 1 day gap — streak broken
    await prefs.setInt(_streakKey, 0);
    return 0;
  }

  Future<void> recordActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final lastActive = prefs.getString(_lastActiveKey);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastActive != null) {
      final lastDate = DateTime.tryParse(lastActive);
      if (lastDate != null) {
        final last = DateTime(lastDate.year, lastDate.month, lastDate.day);
        final diff = today.difference(last).inDays;
        if (diff == 0) return; // Already recorded today
        if (diff == 1) {
          // Consecutive day — increment streak
          final current = prefs.getInt(_streakKey) ?? 0;
          await prefs.setInt(_streakKey, current + 1);
        } else {
          // Gap — reset streak to 1
          await prefs.setInt(_streakKey, 1);
        }
      }
    } else {
      await prefs.setInt(_streakKey, 1);
    }
    await prefs.setString(_lastActiveKey, now.toIso8601String());
  }

  // ─── Sprint Count ─────────────────────────────────────────────────────────────

  Future<int> getTotalCompletedSprints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalSprintsKey) ?? 0;
  }

  Future<void> incrementCompletedSprints() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_totalSprintsKey) ?? 0;
    await prefs.setInt(_totalSprintsKey, current + 1);
    await recordActivity();
    await _updateLeaderboard();
  }

  // ─── Phase Completions ────────────────────────────────────────────────────────

  Future<Map<String, int>> getPhaseCompletions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_phaseCompletionsKey);
    if (raw == null) {
      return {
        'planning': 0,
        'review': 0,
        'locked': 0,
        'active': 0,
        'completed': 0,
      };
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, v as int));
    } catch (_) {
      return {
        'planning': 0,
        'review': 0,
        'locked': 0,
        'active': 0,
        'completed': 0,
      };
    }
  }

  Future<void> recordPhaseCompletion(String phase) async {
    final prefs = await SharedPreferences.getInstance();
    final phases = await getPhaseCompletions();
    phases[phase] = (phases[phase] ?? 0) + 1;
    await prefs.setString(_phaseCompletionsKey, jsonEncode(phases));
  }

  // ─── Leaderboard ──────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_leaderboardKey);
    if (raw == null) return _defaultLeaderboard();
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return _defaultLeaderboard();
    }
  }

  Future<void> _updateLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final sprints = await getTotalCompletedSprints();
    final streak = await getDailyStreak();
    final phases = await getPhaseCompletions();

    final board = await getLeaderboard();
    // Update "YOU" entry
    final youIdx = board.indexWhere((e) => e['isYou'] == true);
    final youEntry = {
      'rank': 1,
      'name': 'YOU',
      'sprints': sprints,
      'streak': streak,
      'phases': phases['completed'] ?? 0,
      'isYou': true,
    };
    if (youIdx >= 0) {
      board[youIdx] = youEntry;
    } else {
      board.insert(0, youEntry);
    }

    // Re-rank by sprints completed
    board.sort((a, b) => (b['sprints'] as int).compareTo(a['sprints'] as int));
    for (int i = 0; i < board.length; i++) {
      board[i] = Map<String, dynamic>.from(board[i])..['rank'] = i + 1;
    }

    await prefs.setString(_leaderboardKey, jsonEncode(board));
  }

  List<Map<String, dynamic>> _defaultLeaderboard() {
    return [
      {
        'rank': 1,
        'name': 'YOU',
        'sprints': 0,
        'streak': 0,
        'phases': 0,
        'isYou': true,
      },
      {
        'rank': 2,
        'name': 'GHOST_DEV_01',
        'sprints': 14,
        'streak': 7,
        'phases': 42,
        'isYou': false,
      },
      {
        'rank': 3,
        'name': 'SPRINT_RUNNER',
        'sprints': 11,
        'streak': 5,
        'phases': 33,
        'isYou': false,
      },
      {
        'rank': 4,
        'name': 'FORGE_MASTER',
        'sprints': 8,
        'streak': 3,
        'phases': 24,
        'isYou': false,
      },
      {
        'rank': 5,
        'name': 'BYTE_BUILDER',
        'sprints': 5,
        'streak': 2,
        'phases': 15,
        'isYou': false,
      },
    ];
  }

  // ─── Milestones ───────────────────────────────────────────────────────────────

  static const List<Map<String, dynamic>> milestones = [
    {'sprints': 1, 'label': 'FIRST_FORGE', 'icon': '⚡'},
    {'sprints': 3, 'label': 'TRIPLE_THREAT', 'icon': '🔥'},
    {'sprints': 5, 'label': 'FIVE_ALIVE', 'icon': '💎'},
    {'sprints': 10, 'label': 'DECADE_RUNNER', 'icon': '🏆'},
    {'sprints': 25, 'label': 'SPRINT_LEGEND', 'icon': '👑'},
  ];

  static String? getNextMilestone(int completedSprints) {
    for (final m in milestones) {
      if ((m['sprints'] as int) > completedSprints) {
        return '${m['icon']} ${m['label']} @ ${m['sprints']} sprints';
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> getEarnedMilestones(int completedSprints) {
    return milestones
        .where((m) => (m['sprints'] as int) <= completedSprints)
        .toList();
  }
}
