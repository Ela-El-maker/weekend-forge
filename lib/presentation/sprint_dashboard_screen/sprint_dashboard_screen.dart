import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/command_palette_widget.dart';
import '../../services/local_storage_service.dart';
import '../../services/background_sync_service.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/notification_service.dart';
import '../../core/di/injection.dart';
import '../providers/preferences_notifier.dart';
import '../../presentation/break_mode_screen/break_mode_screen.dart';
import './widgets/sprint_action_bar_widget.dart';
import './widgets/sprint_build_log_fab_widget.dart';
import './widgets/sprint_mvp_banner_widget.dart';
import './widgets/sprint_progress_rail_widget.dart';
import './widgets/sprint_stage_widget.dart';
import './widgets/sprint_timer_widget.dart';

class SprintDashboardScreen extends ConsumerStatefulWidget {
  const SprintDashboardScreen({super.key});

  @override
  ConsumerState<SprintDashboardScreen> createState() =>
      _SprintDashboardScreenState();
}

class _SprintDashboardScreenState extends ConsumerState<SprintDashboardScreen>
    with TickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late Timer _timer;
  late Timer _persistTimer;
  int _focusSecondsRemaining = 25 * 60;
  int _sprintMinutesRemaining = 148;
  bool _isRunning = true;
  bool _isMvpMode = false;
  int _currentPomodoroCount = 3;
  final int _totalPomodoros = 6;
  int _currentStageIndex = 3;
  bool _glitchTrigger = false;
  SyncStatus _syncStatus = SyncStatus.idle;
  StreamSubscription<SyncStatus>? _syncStatusSub;
  // _isLoadingState removed — loading state handled inline in _loadPersistedState
  bool _showCommandPalette = false;

  // Notification tracking
  bool _notified15MinStage = false;
  bool _notified60MinSprint = false;
  bool _notified30MinSprint = false;

  final List<Map<String, dynamic>> _stagesMaps = [
    {
      'id': 's001',
      'position': 1,
      'title': 'Environment Setup',
      'status': 'completed',
      'estimatedMinutes': 20,
      'actualMinutes': 22,
      'checklistItems': [
        {'id': 'c1', 'text': 'Compiler check', 'completed': true},
        {'id': 'c2', 'text': 'File structure', 'completed': true},
        {'id': 'c3', 'text': 'Makefile', 'completed': true},
      ],
      'definitionOfDone': 'make builds without errors',
    },
    {
      'id': 's002',
      'position': 2,
      'title': 'Socket Creation',
      'status': 'completed',
      'estimatedMinutes': 30,
      'actualMinutes': 28,
      'checklistItems': [
        {'id': 'c4', 'text': 'socket()', 'completed': true},
        {'id': 'c5', 'text': 'setsockopt()', 'completed': true},
        {'id': 'c6', 'text': 'bind()', 'completed': true},
        {'id': 'c7', 'text': 'listen()', 'completed': true},
      ],
      'definitionOfDone': 'Port visible in netstat',
    },
    {
      'id': 's003',
      'position': 3,
      'title': 'Accept Loop',
      'status': 'completed',
      'estimatedMinutes': 25,
      'actualMinutes': 31,
      'checklistItems': [
        {'id': 'c8', 'text': 'accept() blocks', 'completed': true},
        {'id': 'c9', 'text': 'New fd on connection', 'completed': true},
      ],
      'definitionOfDone': 'nc connects without connection refused',
    },
    {
      'id': 's004',
      'position': 4,
      'title': 'Echo Logic',
      'status': 'active',
      'estimatedMinutes': 50,
      'actualMinutes': 38,
      'checklistItems': [
        {'id': 'c10', 'text': 'recv() loop running', 'completed': true},
        {'id': 'c11', 'text': 'Partial-read handling', 'completed': false},
        {'id': 'c12', 'text': 'send() echo back', 'completed': false},
        {'id': 'c13', 'text': 'Loop until disconnect', 'completed': false},
      ],
      'definitionOfDone': 'nc input echoed back verbatim',
    },
    {
      'id': 's005',
      'position': 5,
      'title': 'Error Handling',
      'status': 'pending',
      'estimatedMinutes': 25,
      'actualMinutes': 0,
      'checklistItems': [
        {'id': 'c14', 'text': 'bind failure', 'completed': false},
        {'id': 'c15', 'text': 'listen failure', 'completed': false},
        {'id': 'c16', 'text': 'Port-in-use message', 'completed': false},
      ],
      'definitionOfDone': 'Descriptive error on port-in-use',
    },
    {
      'id': 's006',
      'position': 6,
      'title': 'Testing & Validation',
      'status': 'pending',
      'estimatedMinutes': 30,
      'actualMinutes': 0,
      'checklistItems': [
        {'id': 'c17', 'text': 'Test case 1: basic echo', 'completed': false},
        {'id': 'c18', 'text': 'Test case 2: multi-line', 'completed': false},
        {'id': 'c19', 'text': 'Test case 3: disconnect', 'completed': false},
        {'id': 'c20', 'text': 'All success criteria pass', 'completed': false},
      ],
      'definitionOfDone': 'All 4 success criteria pass',
    },
  ];

  late List<_StageModel> _stages;

  _StageModel get _currentStage => _stages[_currentStageIndex];

  int get _completedStages =>
      _stages.where((s) => s.status == 'completed').length;

  @override
  void initState() {
    super.initState();
    _stages = _stagesMaps.map(_StageModel.fromMap).toList();
    _loadPersistedState();
    _startTimer();
    _initSync();
    NotificationService.instance.init();
    // Auto-persist every 10 seconds
    _persistTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _persistTimerState();
    });
  }

  Future<void> _loadPersistedState() async {
    final saved = await ref.read(localStorageServiceProvider).loadTimerState();
    if (saved == null) return;
    // Only restore if saved recently (within 2 hours)
    final savedAt = DateTime.tryParse(saved.savedAt);
    if (savedAt != null && DateTime.now().difference(savedAt).inHours < 2) {
      setState(() {
        _focusSecondsRemaining = saved.focusSecondsRemaining;
        _sprintMinutesRemaining = saved.sprintMinutesRemaining;
        _isRunning = false; // Always resume paused
        _isMvpMode = saved.isMvpMode;
        _currentPomodoroCount = saved.currentPomodoroCount;
        if (saved.currentStageIndex < _stages.length) {
          _currentStageIndex = saved.currentStageIndex;
        }
      });
    }
  }

  Future<void> _persistTimerState() async {
    await ref
        .read(localStorageServiceProvider)
        .saveTimerState(
          TimerState(
            focusSecondsRemaining: _focusSecondsRemaining,
            sprintMinutesRemaining: _sprintMinutesRemaining,
            isRunning: _isRunning,
            isMvpMode: _isMvpMode,
            currentPomodoroCount: _currentPomodoroCount,
            currentStageIndex: _currentStageIndex,
            savedAt: DateTime.now().toIso8601String(),
          ),
        );
  }

  Future<void> _initSync() async {
    await ref.read(backgroundSyncServiceProvider).init();
    _syncStatusSub?.cancel();
    _syncStatusSub = ref.read(backgroundSyncServiceProvider).syncStatus.listen((
      status,
    ) {
      if (mounted) setState(() => _syncStatus = status);
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isRunning) return;
      setState(() {
        if (_focusSecondsRemaining > 0) {
          _focusSecondsRemaining--;
        } else {
          _isRunning = false;
          HapticFeedback.heavyImpact();
        }
        if (_sprintMinutesRemaining > 0 && _focusSecondsRemaining % 60 == 0) {
          _sprintMinutesRemaining--;
          if (_sprintMinutesRemaining <= 30) {
            _isMvpMode = true;
          }
        }
      });
      _checkNotifications();
    });
  }

  void _checkNotifications() {
    // Stage deadline warning: 15 minutes = 900 seconds remaining in focus timer
    if (_focusSecondsRemaining == 900 && !_notified15MinStage) {
      _notified15MinStage = true;
      NotificationService.instance.showStageDeadlineWarning(
        _currentStage.title,
      );
    }
    // Reset stage notification when timer resets
    if (_focusSecondsRemaining == 25 * 60) {
      _notified15MinStage = false;
    }
    // Sprint time warnings
    if (_sprintMinutesRemaining == 60 && !_notified60MinSprint) {
      _notified60MinSprint = true;
      NotificationService.instance.showSprintTimeWarning(60);
    }
    if (_sprintMinutesRemaining == 30 && !_notified30MinSprint) {
      _notified30MinSprint = true;
      NotificationService.instance.showSprintTimeWarning(30);
    }
  }

  void _startBreak() {
    HapticFeedback.mediumImpact();
    setState(() => _isRunning = false);

    final prefsState = ref.read(preferencesNotifierProvider);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakModeScreen(
          breakMinutes: prefsState.breakMinutes,
          onBreakEnd: () {
            setState(() {
              _isRunning = true;
              _currentPomodoroCount++;
              _focusSecondsRemaining = prefsState.pomodoroMinutes * 60;
            });
          },
        ),
      ),
    );
  }

  // _openDecisionLog and _addBuildLogEntry removed — handled via command palette / build log sheet

  @override
  void dispose() {
    _syncStatusSub?.cancel();
    _timer.cancel();
    _persistTimer.cancel();
    _persistTimerState();
    super.dispose();
  }

  void _toggleTimer() {
    HapticFeedback.mediumImpact();
    setState(() {
      _isRunning = !_isRunning;
      _glitchTrigger = !_glitchTrigger;
    });
    _persistTimerState();
  }

  void _toggleChecklist(String itemId) {
    HapticFeedback.selectionClick();
    setState(() {
      final stageIndex = _currentStageIndex;
      final itemIndex = _stages[stageIndex].checklistItems.indexWhere(
        (i) => i['id'] == itemId,
      );
      if (itemIndex < 0) return;
      final updated = List<Map<String, dynamic>>.from(
        _stages[stageIndex].checklistItems,
      );
      updated[itemIndex] = {
        ...updated[itemIndex],
        'completed': !(updated[itemIndex]['completed'] as bool),
      };
      _stages[stageIndex] = _StageModel(
        id: _stages[stageIndex].id,
        position: _stages[stageIndex].position,
        title: _stages[stageIndex].title,
        status: _stages[stageIndex].status,
        estimatedMinutes: _stages[stageIndex].estimatedMinutes,
        actualMinutes: _stages[stageIndex].estimatedMinutes + 10,
        checklistItems: updated,
        definitionOfDone: _stages[stageIndex].definitionOfDone,
      );
    });
  }

  void _completeStage() {
    HapticFeedback.heavyImpact();
    setState(() {
      _stages[_currentStageIndex] = _StageModel(
        id: _currentStage.id,
        position: _currentStage.position,
        title: _currentStage.title,
        status: 'completed',
        estimatedMinutes: _currentStage.estimatedMinutes,
        actualMinutes: _currentStage.estimatedMinutes + 10,
        checklistItems: _currentStage.checklistItems,
        definitionOfDone: _currentStage.definitionOfDone,
      );
      if (_currentStageIndex < _stages.length - 1) {
        _currentStageIndex++;
        _focusSecondsRemaining = 25 * 60;
        _currentPomodoroCount = 1;
      }
      _glitchTrigger = !_glitchTrigger;
    });
    _persistTimerState();
  }

  void _openCommandPalette() {
    HapticFeedback.mediumImpact();
    setState(() => _showCommandPalette = true);
  }

  void _closeCommandPalette() {
    setState(() => _showCommandPalette = false);
  }

  void _handleCommand(String command) {
    switch (command) {
      case 'sprint.pause':
        _toggleTimer();
        break;
      case 'sprint.break':
        _startBreak();
        break;
      case 'sprint.stage_done':
        _completeStage();
        break;
      case 'log.add':
        _showBuildLogSheet(context);
        break;
      case 'nav.history':
        Navigator.pushNamed(context, AppRoutes.historyScreen);
        break;
      case 'nav.settings':
        Navigator.pushNamed(context, AppRoutes.profileScreen);
        break;
      case 'sprint.lock':
        Navigator.pushNamed(context, AppRoutes.sprintLockScreen);
        break;
      case 'ai.judge':
        Navigator.pushNamed(context, AppRoutes.judgementDayScreen);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Listener(
          // Two-finger tap detection
          onPointerDown: (_) {},
          child: GestureDetector(
            onTap: () {
              if (_showCommandPalette) _closeCommandPalette();
            },
            child: Stack(
              children: [
                isTablet
                    ? _buildTabletLayout(bottomPadding)
                    : _buildPhoneLayout(bottomPadding),
                // Two-finger tap overlay for command palette
                Positioned.fill(
                  child: _TwoFingerTapDetector(
                    onTwoFingerTap: _openCommandPalette,
                  ),
                ),
                // Command palette overlay
                if (_showCommandPalette)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: _closeCommandPalette,
                      child: Container(
                        color: Colors.black.withAlpha(160),
                        child: CommandPaletteWidget(
                          onClose: _closeCommandPalette,
                          onCommand: _handleCommand,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: SprintBuildLogFabWidget(
        onTap: () => _showBuildLogSheet(context),
      ),
      bottomNavigationBar: AppNavigationWidget(
        currentIndex: 3,
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.homeScreen,
            AppRoutes.vaultScreen,
            AppRoutes.fridayReviewScreen,
            AppRoutes.sprintDashboardScreen,
            AppRoutes.reflectionScreen,
          ];
          if (index != 3) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              routes[index],
              (route) => false,
            );
          }
        },
      ),
    );
  }

  Widget _buildPhoneLayout(double bottomPadding) {
    return GlitchTransition(
      trigger: _glitchTrigger,
      duration: const Duration(milliseconds: 350),
      child: Column(
        children: [
          _buildTopRail(),
          if (_isMvpMode) const SprintMvpBannerWidget(),
          Expanded(
            child: ScanlineOverlay(
              opacity: 0.035,
              lineSpacing: 3,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(bottom: bottomPadding + 80),
                child: Column(
                  children: [
                    SprintTimerWidget(
                      secondsRemaining: _focusSecondsRemaining,
                      isRunning: _isRunning,
                      pomodoroCount: _currentPomodoroCount,
                      totalPomodoros: _totalPomodoros,
                      onToggle: _toggleTimer,
                      isMvpMode: _isMvpMode,
                    ),
                    const SizedBox(height: 12),
                    SprintStageWidget(
                      stage: _currentStage,
                      onChecklistToggle: _toggleChecklist,
                    ),
                    const SizedBox(height: 12),
                    SprintProgressRailWidget(
                      stages: _stages,
                      currentIndex: _currentStageIndex,
                    ),
                    const SizedBox(height: 12),
                    SprintActionBarWidget(
                      onStageDone: _completeStage,
                      onBlocked: () => _showBlockedSheet(context),
                      onEndSprint: () => Navigator.pushNamed(
                        context,
                        AppRoutes.reflectionScreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSyncStatusBar(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(double bottomPadding) {
    return Row(
      children: [
        SizedBox(
          width: 260,
          child: Column(
            children: [
              const SizedBox(height: 16),
              SprintProgressRailWidget(
                stages: _stages,
                currentIndex: _currentStageIndex,
                vertical: true,
              ),
            ],
          ),
        ),
        Container(width: 1, color: AppTheme.glassBorder),
        Expanded(
          child: GlitchTransition(
            trigger: _glitchTrigger,
            duration: const Duration(milliseconds: 350),
            child: Column(
              children: [
                _buildTopRail(),
                if (_isMvpMode) const SprintMvpBannerWidget(),
                Expanded(
                  child: ScanlineOverlay(
                    opacity: 0.035,
                    lineSpacing: 3,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: bottomPadding + 80),
                      child: Column(
                        children: [
                          SprintTimerWidget(
                            secondsRemaining: _focusSecondsRemaining,
                            isRunning: _isRunning,
                            pomodoroCount: _currentPomodoroCount,
                            totalPomodoros: _totalPomodoros,
                            onToggle: _toggleTimer,
                            isMvpMode: _isMvpMode,
                          ),
                          SprintStageWidget(
                            stage: _currentStage,
                            onChecklistToggle: _toggleChecklist,
                          ),
                          SprintActionBarWidget(
                            onStageDone: _completeStage,
                            onBlocked: () => _showBlockedSheet(context),
                            onEndSprint: () => Navigator.pushNamed(
                              context,
                              AppRoutes.reflectionScreen,
                            ),
                          ),
                          _buildSyncStatusBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopRail() {
    final hours = _sprintMinutesRemaining ~/ 60;
    final minutes = _sprintMinutesRemaining % 60;
    final isLow = _sprintMinutesRemaining <= 60;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '> MISSION_CONSOLE',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'TCP_ECHO_SERVER // STAGE_${_currentStageIndex + 1}/${_stages.length} // ${_completedStages}_DONE',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isLow
                  ? AppTheme.error.withAlpha(20)
                  : AppTheme.surfaceVariant,
              border: Border.all(
                color: isLow ? AppTheme.error : AppTheme.border,
              ),
            ),
            child: Text(
              hours > 0
                  ? '${hours}h ${minutes.toString().padLeft(2, '0')}m'
                  : '${minutes}m LEFT',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isLow ? AppTheme.error : AppTheme.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSyncStatusBar() {
    final isOnline = _syncStatus.isOnline;
    final color = isOnline ? AppTheme.primary : AppTheme.amber;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(10),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            color: isOnline ? AppTheme.primary : AppTheme.amber,
          ),
          const SizedBox(width: 8),
          Text(
            '// SYNC: ${_syncStatus.label}',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.8,
            ),
          ),
          const Spacer(),
          if (!isOnline)
            GestureDetector(
              onTap: () => ref.read(backgroundSyncServiceProvider).syncNow(),
              child: const Text(
                '> RETRY',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.amber,
                  letterSpacing: 0.8,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showBlockedSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _BlockedSheet(
        onContinue: () => Navigator.pop(context),
        onSimplify: () {
          Navigator.pop(context);
          HapticFeedback.mediumImpact();
        },
        onStuck: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showBuildLogSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _BuildLogSheet(),
    );
  }
}

class _StageModel {
  final String id;
  final int position;
  final String title;
  final String status;
  final int estimatedMinutes;
  final int actualMinutes;
  final List<Map<String, dynamic>> checklistItems;
  final String definitionOfDone;

  const _StageModel({
    required this.id,
    required this.position,
    required this.title,
    required this.status,
    required this.estimatedMinutes,
    required this.actualMinutes,
    required this.checklistItems,
    required this.definitionOfDone,
  });

  factory _StageModel.fromMap(Map<String, dynamic> map) {
    return _StageModel(
      id: map['id'] as String,
      position: map['position'] as int,
      title: map['title'] as String,
      status: map['status'] as String,
      estimatedMinutes: map['estimatedMinutes'] as int,
      actualMinutes: map['actualMinutes'] as int,
      checklistItems: (map['checklistItems'] as List)
          .map((i) => Map<String, dynamic>.from(i as Map))
          .toList(),
      definitionOfDone: map['definitionOfDone'] as String,
    );
  }
}

class _BlockedSheet extends StatelessWidget {
  final VoidCallback onContinue;
  final VoidCallback onSimplify;
  final VoidCallback onStuck;

  const _BlockedSheet({
    required this.onContinue,
    required this.onSimplify,
    required this.onStuck,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.warning.withAlpha(77)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'BLOCKED',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.warning,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'What is blocking you?',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _BlockedOption(
            icon: Icons.play_arrow_rounded,
            title: 'Log it and continue',
            subtitle: 'Note the blocker, keep building',
            color: AppTheme.success,
            onTap: onContinue,
          ),
          const SizedBox(height: 8),
          _BlockedOption(
            icon: Icons.content_cut_rounded,
            title: 'Simplify this stage',
            subtitle: 'Reduce what this stage delivers',
            color: AppTheme.warning,
            onTap: onSimplify,
          ),
          const SizedBox(height: 8),
          _BlockedOption(
            icon: Icons.help_outline_rounded,
            title: 'I\'m technically stuck',
            subtitle: 'Extended recovery flow',
            color: AppTheme.error,
            onTap: onStuck,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _BlockedOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _BlockedOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(51)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withAlpha(38),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}

class _BuildLogSheet extends StatefulWidget {
  @override
  State<_BuildLogSheet> createState() => _BuildLogSheetState();
}

class _BuildLogSheetState extends State<_BuildLogSheet> {
  final _controller = TextEditingController();
  String _selectedType = 'milestone';

  final List<Map<String, dynamic>> _logEntries = [
    {
      'time': '10:31',
      'type': 'milestone',
      'content':
          'Socket created, bound, listening. Server accepts connections.',
      'pinned': false,
    },
    {
      'time': '10:58',
      'type': 'discovery',
      'content': 'recv() returned 73 bytes. Partial read. Need loop.',
      'pinned': false,
    },
    {
      'time': '11:14',
      'type': 'blocker',
      'content': 'Read loop not terminating. Cannot find request end.',
      'pinned': false,
    },
  ];

  final List<String> _types = [
    'milestone',
    'discovery',
    'decision',
    'blocker',
    'resolved',
    'abandoned',
  ];

  Color _typeColor(String type) {
    switch (type) {
      case 'milestone':
        return AppTheme.success;
      case 'discovery':
        return AppTheme.researchColor;
      case 'decision':
        return AppTheme.primary;
      case 'blocker':
        return AppTheme.error;
      case 'resolved':
        return AppTheme.success;
      case 'abandoned':
        return AppTheme.textMuted;
      default:
        return AppTheme.textSecondary;
    }
  }

  void _togglePin(int index) {
    HapticFeedback.mediumImpact();
    setState(() {
      _logEntries[index] = {
        ..._logEntries[index],
        'pinned': !(_logEntries[index]['pinned'] as bool? ?? false),
      };
      // Sort: pinned items first
      _logEntries.sort((a, b) {
        final aPinned = a['pinned'] as bool? ?? false;
        final bPinned = b['pinned'] as bool? ?? false;
        if (aPinned == bPinned) return 0;
        return aPinned ? -1 : 1;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.glassBorder),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.glassBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Spacer(),
                const Text(
                  'BUILD LOG',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(
                  Icons.push_pin_rounded,
                  size: 11,
                  color: AppTheme.textMuted,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Long-press to pin entries',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Divider(height: 1, color: AppTheme.glassBorder),
          Expanded(
            child: _logEntries.isEmpty
                ? _buildEmptyLog()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _logEntries.length,
                    itemBuilder: (context, index) {
                      final entry = _logEntries[index];
                      final color = _typeColor(entry['type'] as String);
                      final isPinned = entry['pinned'] as bool? ?? false;
                      return GestureDetector(
                        onLongPress: () => _togglePin(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isPinned
                                ? AppTheme.primary.withAlpha(10)
                                : Colors.transparent,
                            border: isPinned
                                ? Border.all(
                                    color: AppTheme.primary.withAlpha(60),
                                  )
                                : null,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isPinned)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    right: 6,
                                    top: 2,
                                  ),
                                  child: Icon(
                                    Icons.push_pin_rounded,
                                    size: 10,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              Text(
                                entry['time'] as String,
                                style: const TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withAlpha(31),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  (entry['type'] as String).toUpperCase(),
                                  style: TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry['content'] as String,
                                  style: const TextStyle(
                                    fontFamily: 'Manrope',
                                    fontSize: 13,
                                    color: AppTheme.textPrimary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(height: 1, color: AppTheme.glassBorder),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).padding.bottom + 16,
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _types.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final type = _types[index];
                      final isSelected = _selectedType == type;
                      final color = _typeColor(type);
                      return GestureDetector(
                        onTap: () => setState(() => _selectedType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withAlpha(38)
                                : AppTheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isSelected
                                  ? color.withAlpha(89)
                                  : AppTheme.glassBorder,
                            ),
                          ),
                          child: Text(
                            type[0].toUpperCase() + type.substring(1),
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? color : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13,
                          color: AppTheme.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'What just happened?',
                          hintStyle: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                          filled: true,
                          fillColor: AppTheme.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.glassBorder,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.glassBorder,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        if (_controller.text.trim().isEmpty) return;
                        setState(() {
                          _logEntries.insert(0, {
                            'time': TimeOfDay.now().format(context),
                            'type': _selectedType,
                            'content': _controller.text.trim(),
                            'pinned': false,
                          });
                          _controller.clear();
                        });
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLog() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BUILD_LOG // NO_ENTRIES',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '  ┌──────────────────────────┐',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  '  │  BUILD_LOG: EMPTY        │',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  '  │  ENTRIES: 0              │',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  '  │  STATUS: SPRINT_ACTIVE   │',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  '  └──────────────────────────┘',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No build log entries yet.\nLog milestones, discoveries, decisions,\nblockers, and resolved issues below.',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.textSecondary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detects two-finger tap gestures
class _TwoFingerTapDetector extends StatefulWidget {
  final VoidCallback onTwoFingerTap;

  const _TwoFingerTapDetector({required this.onTwoFingerTap});

  @override
  State<_TwoFingerTapDetector> createState() => _TwoFingerTapDetectorState();
}

class _TwoFingerTapDetectorState extends State<_TwoFingerTapDetector> {
  int _pointerCount = 0;
  bool _twoFingerDetected = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _pointerCount++;
        if (_pointerCount == 2 && !_twoFingerDetected) {
          _twoFingerDetected = true;
          widget.onTwoFingerTap();
        }
      },
      onPointerUp: (event) {
        _pointerCount = (_pointerCount - 1).clamp(0, 10);
        if (_pointerCount == 0) _twoFingerDetected = false;
      },
      onPointerCancel: (event) {
        _pointerCount = (_pointerCount - 1).clamp(0, 10);
        if (_pointerCount == 0) _twoFingerDetected = false;
      },
    );
  }
}
