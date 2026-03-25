import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../widgets/app_navigation.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/stats_service.dart';
import '../providers/auth_notifier.dart';
import '../providers/preferences_notifier.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _isSaving = false;
  late AnimationController _animController;

  int _pomodoroMinutes = 25;
  int _breakMinutes = 5;
  String _timezone = 'UTC';
  bool _publicProfile = false;

  int _dailyStreak = 0;
  int _totalSprints = 0;
  List<Map<String, dynamic>> _leaderboard = [];
  List<Map<String, dynamic>> _earnedMilestones = [];
  String? _nextMilestone;
  bool _isLoadingStats = true;

  // Weekly digest data
  final List<Map<String, dynamic>> _weeklyPatterns = [
    {'label': 'DEEP_FOCUS_BLOCKS', 'value': 'Tue & Thu mornings', 'icon': '⚡'},
    {
      'label': 'SCOPE_CREEP_RISK',
      'value': 'High on day 2 of sprint',
      'icon': '⚠',
    },
    {
      'label': 'PEAK_VELOCITY',
      'value': 'Stage 3 → Stage 4 transitions',
      'icon': '↑',
    },
  ];

  final Map<String, dynamic> _bestSprint = {
    'name': 'In-Memory Key-Value Store',
    'completionRate': 100,
    'timeAccuracy': 98,
    'rating': 5,
  };

  final Map<String, dynamic> _toughestStage = {
    'name': 'IMPLEMENTATION',
    'sprint': 'TCP Echo Server',
    'overrunMinutes': 42,
    'reason': 'Partial-read edge cases',
  };

  final List<String> _nextWeekRecs = [
    'Schedule deep-work blocks Tue/Thu 09:00–12:00',
    'Cap scope at 5 MoSCoW items before locking sprint',
    'Add 20% buffer to IMPLEMENTATION stage estimates',
    'Review vault entries before each sprint kickoff',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    // AuthNotifier handles load on init. We can watch it in build()
    final prefsState = ref.read(preferencesNotifierProvider);
    _pomodoroMinutes = prefsState.pomodoroMinutes;
    _breakMinutes = prefsState.breakMinutes;
    _timezone = prefsState.timezone;

    setState(() => _isLoading = false);
    _animController.forward();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoadingStats = true);
    await StatsService.instance.recordActivity();
    final streak = await StatsService.instance.getDailyStreak();
    final sprints = await StatsService.instance.getTotalCompletedSprints();
    final board = await StatsService.instance.getLeaderboard();
    final earned = StatsService.getEarnedMilestones(sprints);
    final next = StatsService.getNextMilestone(sprints);
    if (mounted) {
      setState(() {
        _dailyStreak = streak;
        _totalSprints = sprints;
        _leaderboard = board;
        _earnedMilestones = earned;
        _nextMilestone = next;
        _isLoadingStats = false;
      });
    }
  }

  Future<void> _savePreferences() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);

    await ref
        .read(preferencesNotifierProvider.notifier)
        .setTimerSettings(_pomodoroMinutes, _breakMinutes);

    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PREFERENCES_SAVED',
            style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11),
          ),
          backgroundColor: AppTheme.primaryContainer,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _logout() async {
    HapticFeedback.mediumImpact();
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.authScreen,
        (r) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          ScanlineOverlay(
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildUserCard(),
                                const SizedBox(height: 16),
                                _buildStatsSection(),
                                const SizedBox(height: 16),
                                _buildWeeklyDigestSection(),
                                const SizedBox(height: 16),
                                _buildPreferencesSection(),
                                const SizedBox(height: 16),
                                _buildActionsSection(),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MainShell.buildNavBar(context, 4),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: const Row(
        children: [
          Text(
            '[PROFILE_SETTINGS]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard() {
    final authState = ref.watch(authNotifierProvider);
    final name = authState.user?.name ?? 'USER';
    final email = authState.user?.email ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.primary),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            color: AppTheme.primaryContainer,
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 20,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyDigestSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              '// WEEKLY_DIGEST',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textMuted,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryContainer,
                border: Border.all(color: AppTheme.primary),
              ),
              child: const Text(
                'THIS_WEEK',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 7,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Top Patterns
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '> TOP_PATTERNS',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              ..._weeklyPatterns.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['icon'] as String,
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['label'] as String,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 9,
                                color: AppTheme.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p['value'] as String,
                              style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Best Sprint & Toughest Stage side by side
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '> BEST_SPRINT',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bestSprint['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    _buildDigestMetricRow(
                      'COMPLETION',
                      '${_bestSprint['completionRate']}%',
                      AppTheme.primary,
                    ),
                    const SizedBox(height: 4),
                    _buildDigestMetricRow(
                      'TIME_ACC',
                      '${_bestSprint['timeAccuracy']}%',
                      AppTheme.primary,
                    ),
                    const SizedBox(height: 4),
                    _buildDigestMetricRow(
                      'RATING',
                      '★ ${_bestSprint['rating']}/5',
                      AppTheme.amber,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '> TOUGHEST_STAGE',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.amber,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _toughestStage['name'] as String,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _toughestStage['sprint'] as String,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    _buildDigestMetricRow(
                      'OVERRUN',
                      '+${_toughestStage['overrunMinutes']}m',
                      AppTheme.error,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '// ${_toughestStage['reason']}',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Next Week Recommendations
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '> NEXT_WEEK_RECOMMENDATIONS',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.amber,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              ..._nextWeekRecs.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key + 1}.',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDigestMetricRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 8,
            color: AppTheme.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: valueColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '// STATS',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCell(
                  'STREAK',
                  _isLoadingStats ? '...' : '$_dailyStreak days',
                ),
              ),
              Container(width: 1, height: 48, color: AppTheme.gridLine),
              Expanded(
                child: _buildStatCell(
                  'SPRINTS',
                  _isLoadingStats ? '...' : '$_totalSprints',
                ),
              ),
              Container(width: 1, height: 48, color: AppTheme.gridLine),
              Expanded(child: _buildStatCell('SHIPPED', '10')),
              Container(width: 1, height: 48, color: AppTheme.gridLine),
              Expanded(child: _buildStatCell('RATE', '83%')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildMilestonesSection(),
        const SizedBox(height: 16),
        _buildLeaderboardSection(),
      ],
    );
  }

  Widget _buildMilestonesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '// MILESTONES',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_earnedMilestones.isEmpty)
                const Text(
                  '// Complete your first sprint to earn milestones',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _earnedMilestones
                      .map(
                        (m) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryContainer,
                            border: Border.all(color: AppTheme.primary),
                          ),
                          child: Text(
                            '${m['icon']} ${m['label']}',
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              if (_nextMilestone != null) ...[
                const SizedBox(height: 10),
                Container(height: 1, color: AppTheme.gridLine),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'NEXT: ',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      _nextMilestone!,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.amber,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '// LOCAL_LEADERBOARD',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppTheme.border)),
                ),
                child: Row(
                  children: const [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '#',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'HANDLE',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        'SPRINTS',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        'STREAK',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoadingStats)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                      strokeWidth: 1.5,
                    ),
                  ),
                )
              else
                ..._leaderboard.take(5).map((entry) {
                  final isYou = entry['isYou'] == true;
                  final rank = entry['rank'] as int? ?? 0;
                  final rankColor = rank == 1
                      ? AppTheme.amber
                      : rank == 2
                      ? AppTheme.textSecondary
                      : rank == 3
                      ? const Color(0xFFCD7F32)
                      : AppTheme.textMuted;

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isYou
                          ? AppTheme.primaryContainer
                          : Colors.transparent,
                      border: const Border(
                        top: BorderSide(color: AppTheme.gridLine, width: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            '#$rank',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: rankColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry['name'] as String? ?? '',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: isYou
                                  ? FontWeight.w700
                                  : FontWeight.normal,
                              color: isYou
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '${entry['sprints'] ?? 0}',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isYou
                                  ? AppTheme.primary
                                  : AppTheme.textSecondary,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        SizedBox(
                          width: 48,
                          child: Text(
                            '${entry['streak'] ?? 0}d',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              color: isYou
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '// PREFERENCES',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            children: [
              _buildPrefRow(
                label: 'POMODORO_LENGTH',
                value: '$_pomodoroMinutes min',
                onDecrease: _pomodoroMinutes > 15
                    ? () => setState(() => _pomodoroMinutes -= 5)
                    : null,
                onIncrease: _pomodoroMinutes < 60
                    ? () => setState(() => _pomodoroMinutes += 5)
                    : null,
              ),
              const SizedBox(height: 12),
              _buildPrefRow(
                label: 'BREAK_LENGTH',
                value: '$_breakMinutes min',
                onDecrease: _breakMinutes > 3
                    ? () => setState(() => _breakMinutes -= 1)
                    : null,
                onIncrease: _breakMinutes < 15
                    ? () => setState(() => _breakMinutes += 1)
                    : null,
              ),
              const SizedBox(height: 12),
              _buildTimezoneRow(),
              const SizedBox(height: 12),
              _buildToggleRow(
                'PUBLIC_PROFILE',
                _publicProfile,
                (v) => setState(() => _publicProfile = v),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _isSaving ? null : _savePreferences,
                child: Container(
                  width: double.infinity,
                  height: 44,
                  color: _isSaving ? AppTheme.primaryMuted : AppTheme.primary,
                  child: Center(
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppTheme.background,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            '> SAVE_PREFERENCES',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 12,
                              color: AppTheme.background,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrefRow({
    required String label,
    required String value,
    VoidCallback? onDecrease,
    VoidCallback? onIncrease,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 14,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        _buildAdjBtn('-', onDecrease),
        const SizedBox(width: 8),
        _buildAdjBtn('+', onIncrease),
      ],
    );
  }

  Widget _buildAdjBtn(String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: onTap != null ? AppTheme.primaryContainer : AppTheme.surface,
          border: Border.all(
            color: onTap != null ? AppTheme.primary : AppTheme.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: onTap != null ? AppTheme.primary : AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimezoneRow() {
    final timezones = [
      'UTC',
      'US/Eastern',
      'US/Pacific',
      'Europe/London',
      'Asia/Tokyo',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TIMEZONE',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 9,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: timezones
              .map(
                (tz) => GestureDetector(
                  onTap: () => setState(() => _timezone = tz),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _timezone == tz
                          ? AppTheme.primaryContainer
                          : Colors.transparent,
                      border: Border.all(
                        color: _timezone == tz
                            ? AppTheme.primary
                            : AppTheme.border,
                      ),
                    ),
                    child: Text(
                      tz,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: _timezone == tz
                            ? AppTheme.primary
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildToggleRow(
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => onChanged(!value),
          child: Container(
            width: 44,
            height: 24,
            decoration: BoxDecoration(
              color: value ? AppTheme.primaryContainer : AppTheme.surface,
              border: Border.all(
                color: value ? AppTheme.primary : AppTheme.border,
              ),
            ),
            child: Center(
              child: Text(
                value ? 'ON' : 'OFF',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: value ? AppTheme.primary : AppTheme.textMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '// ACTIONS',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _logout,
          child: Container(
            width: double.infinity,
            height: 44,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.error),
            ),
            child: const Center(
              child: Text(
                '> LOGOUT',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppTheme.error,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
