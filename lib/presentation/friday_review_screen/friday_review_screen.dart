import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../services/terminal_effects_service.dart';
import '../../core/di/injection.dart';
import '../providers/project_notifier.dart';
import '../../services/notification_service.dart';
import './widgets/friday_moscow_section_widget.dart';
import './widgets/friday_review_section_widget.dart';
import './widgets/friday_risk_section_widget.dart';
import './widgets/friday_stages_section_widget.dart';

class FridayReviewScreen extends ConsumerStatefulWidget {
  const FridayReviewScreen({super.key});

  @override
  ConsumerState<FridayReviewScreen> createState() => _FridayReviewScreenState();
}

class _FridayReviewScreenState extends ConsumerState<FridayReviewScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late AnimationController _entranceController;
  bool _isLoading = true;
  // ignore: unused_field — retained for future sync indicator

  final Map<String, dynamic> _contractData = {
    'projectName': 'TCP Echo Server',
    'tier': 'Tier 2',
    'domain': 'networking',
    'generatedAt': 'Thursday 10:00 PM',
    'objective':
        'Build a single-threaded TCP echo server in C that accepts connections on port 8080, reads client input, echoes it back verbatim, and validates correctly with netcat.',
    'successCriteria': [
      'nc localhost 8080 echoes every line of input back',
      'Server accepts new connection after previous client disconnects',
      'No memory leaks on clean disconnect',
      'Tested with at least 3 distinct inputs',
    ],
    'constraints': [
      'Single-threaded only — no concurrency this sprint',
      'C only — no external libraries beyond POSIX',
      'Must compile with -Wall -Wextra without warnings',
      'Validation tool: netcat only',
    ],
    'estimatedCompletionPct': 78,
    'totalBudgetMinutes': 270,
    'sprintWindow': 'Saturday 9:00 AM – 2:30 PM',
  };

  final List<Map<String, dynamic>> _moscowMaps = [
    {
      'id': 'm001',
      'label': 'TCP socket creation and binding',
      'category': 'must',
      'estimatedMinutes': 20,
      'accepted': true,
      'riskFlag': false,
    },
    {
      'id': 'm002',
      'label': 'listen() + accept() loop',
      'category': 'must',
      'estimatedMinutes': 25,
      'accepted': true,
      'riskFlag': false,
    },
    {
      'id': 'm003',
      'label': 'recv()/send() echo loop with partial-read handling',
      'category': 'must',
      'estimatedMinutes': 40,
      'accepted': true,
      'riskFlag': true,
    },
    {
      'id': 'm004',
      'label': 'Clean disconnect and socket close',
      'category': 'must',
      'estimatedMinutes': 15,
      'accepted': true,
      'riskFlag': false,
    },
    {
      'id': 'm005',
      'label': 'Error handling for bind/listen failures',
      'category': 'should',
      'estimatedMinutes': 20,
      'accepted': true,
      'riskFlag': false,
    },
    {
      'id': 'm006',
      'label': 'Signal handler for SIGINT clean shutdown',
      'category': 'could',
      'estimatedMinutes': 25,
      'accepted': false,
      'riskFlag': false,
    },
    {
      'id': 'm007',
      'label': 'Multi-client support via fork()',
      'category': 'wont',
      'estimatedMinutes': 90,
      'accepted': true,
      'riskFlag': false,
    },
  ];

  final List<Map<String, dynamic>> _stagesMaps = [
    {
      'id': 's001',
      'position': 1,
      'title': 'Environment Setup',
      'description': 'Compiler check, file structure, Makefile',
      'definitionOfDone': 'make builds without errors',
      'estimatedMinutes': 20,
      'accepted': true,
    },
    {
      'id': 's002',
      'position': 2,
      'title': 'Socket Creation',
      'description': 'socket(), setsockopt(), bind(), listen()',
      'definitionOfDone': 'Server starts, no crash, port visible in netstat',
      'estimatedMinutes': 30,
      'accepted': true,
    },
    {
      'id': 's003',
      'position': 3,
      'title': 'Accept Loop',
      'description': 'accept() blocks, new fd on connection',
      'definitionOfDone': 'nc connects without connection refused',
      'estimatedMinutes': 25,
      'accepted': true,
    },
    {
      'id': 's004',
      'position': 4,
      'title': 'Echo Logic',
      'description': 'recv() loop with partial-read handling, send() echo',
      'definitionOfDone': 'nc input echoed back verbatim',
      'estimatedMinutes': 50,
      'accepted': true,
    },
    {
      'id': 's005',
      'position': 5,
      'title': 'Error Handling',
      'description': 'Graceful errors on bind/listen/accept failures',
      'definitionOfDone': 'Descriptive error on port-in-use',
      'estimatedMinutes': 25,
      'accepted': true,
    },
    {
      'id': 's006',
      'position': 6,
      'title': 'Testing & Validation',
      'description': '3+ test cases with netcat, edge cases',
      'definitionOfDone': 'All 4 success criteria pass',
      'estimatedMinutes': 30,
      'accepted': true,
    },
  ];

  final List<Map<String, dynamic>> _riskMaps = [
    {
      'id': 'r001',
      'flag': 'Partial recv() reads — most common beginner trap in TCP',
      'severity': 'high',
      'mitigation':
          'Loop recv() until CRLF or 0 bytes. Budget extra time in Stage 4.',
    },
    {
      'id': 'r002',
      'flag': 'Port 8080 already in use from prior run',
      'severity': 'medium',
      'mitigation': 'Use SO_REUSEADDR. Add to Stage 2 checklist.',
    },
    {
      'id': 'r003',
      'flag': 'Scope creep into multi-client before echo works',
      'severity': 'high',
      'mitigation': 'Multi-client is WONT. Sprint contract enforces this.',
    },
  ];

  late List<_MoscowItem> _moscowItems;
  late List<_StageItem> _stageItems;
  late List<_RiskItem> _riskItems;

  int _acceptedSections = 0;
  final int _totalSections = 5;

  bool _isSynthesizing = false;
  // _isSynthesized removed — synthesis state driven by _isSynthesizing/_synthesisError
  String? _synthesisError;

  @override
  void initState() {
    super.initState();
    _moscowItems = _moscowMaps.map(_MoscowItem.fromMap).toList();
    _stageItems = _stagesMaps.map(_StageItem.fromMap).toList();
    _riskItems = _riskMaps.map(_RiskItem.fromMap).toList();
    _acceptedSections = 2;

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    await ref.read(backgroundSyncServiceProvider).init();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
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
        child: ScanlineOverlay(
          opacity: 0.035,
          lineSpacing: 3,
          child: Column(
            children: [
              Expanded(
                child: _isLoading
                    ? TerminalShimmerList(
                        label: 'LOADING_SPRINT_CONTRACT',
                        count: 5,
                      )
                    : isTablet
                    ? _buildTabletLayout(bottomPadding)
                    : _buildPhoneLayout(bottomPadding),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppNavigationWidget(
        currentIndex: 2,
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.homeScreen,
            AppRoutes.vaultScreen,
            AppRoutes.fridayReviewScreen,
            AppRoutes.sprintDashboardScreen,
            AppRoutes.reflectionScreen,
          ];
          if (index != 2) {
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
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildBriefHeader()),
        SliverToBoxAdapter(child: _buildProgressBar()),
        SliverToBoxAdapter(
          child: FridayReviewSectionWidget(
            sectionNumber: 1,
            title: 'Sprint Objective',
            subtitle: 'What you are building this weekend',
            isAccepted: true,
            child: _buildObjectiveContent(),
          ),
        ),
        SliverToBoxAdapter(
          child: FridayReviewSectionWidget(
            sectionNumber: 2,
            title: 'Success Criteria',
            subtitle: 'How you will know you\'re done',
            isAccepted: true,
            child: _buildSuccessCriteriaContent(),
          ),
        ),
        SliverToBoxAdapter(
          child: FridayReviewSectionWidget(
            sectionNumber: 3,
            title: 'Constraints',
            subtitle: 'What you will not do',
            isAccepted: false,
            child: _buildConstraintsContent(),
          ),
        ),
        SliverToBoxAdapter(
          child: FridayMoscowSectionWidget(
            items: _moscowItems,
            onItemAction: (dynamic item, String action) =>
                _handleMoscowAction(item as _MoscowItem, action),
          ),
        ),
        SliverToBoxAdapter(
          child: FridayStagesSectionWidget(
            stages: _stageItems,
            totalBudgetMinutes: _contractData['totalBudgetMinutes'] as int,
          ),
        ),
        SliverToBoxAdapter(child: FridayRiskSectionWidget(risks: _riskItems)),
        if (_isSynthesizing)
          SliverToBoxAdapter(child: _buildSynthesisShimmer()),
        if (_synthesisError != null && !_isSynthesizing)
          SliverToBoxAdapter(child: _buildSynthesisError()),
        SliverToBoxAdapter(child: _buildProceedButton(bottomPadding)),
        SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
      ],
    );
  }

  Widget _buildTabletLayout(double bottomPadding) {
    return Row(
      children: [
        Expanded(flex: 3, child: _buildPhoneLayout(bottomPadding)),
        Container(width: 1, color: AppTheme.glassBorder),
        SizedBox(
          width: 280,
          child: Column(
            children: [const SizedBox(height: 20), _buildSidebarSummary()],
          ),
        ),
      ],
    );
  }

  Widget _buildBriefHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '> SYS.SCOPE_LOCK // FRIDAY_REVIEW',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.amber,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Text(
                _contractData['generatedAt'] as String,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            (_contractData['projectName'] as String).toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${(_contractData['domain'] as String).toUpperCase()} // ${_contractData['tier']}',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final pct = _acceptedSections / _totalSections;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.gridLine)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SECTIONS_ACCEPTED: $_acceptedSections/$_totalSections',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '${(pct * 100).round()}%',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            height: 3,
            width: double.infinity,
            color: AppTheme.surfaceVariant,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: pct.clamp(0.0, 1.0),
              child: Container(color: AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectiveContent() {
    return Text(
      _contractData['objective'] as String,
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14,
        color: AppTheme.textPrimary,
        height: 1.6,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildSuccessCriteriaContent() {
    final criteria = _contractData['successCriteria'] as List<String>;
    return Column(
      children: criteria.asMap().entries.map((e) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.success.withAlpha(31),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.success.withAlpha(77)),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: AppTheme.success,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  e.value,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildConstraintsContent() {
    final constraints = _contractData['constraints'] as List<String>;
    return Column(
      children: constraints.map((c) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.block_rounded, size: 14, color: AppTheme.error),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  c,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProceedButton(double bottomPadding) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.pushNamed(context, AppRoutes.scopeNegotiationScreen);
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withAlpha(77),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppTheme.textPrimary,
              ),
              SizedBox(width: 8),
              Text(
                'Proceed to Scope Check',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarSummary() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'BRIEF SUMMARY',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _SidebarStat(
            label: 'Must-Haves',
            value: '${_moscowItems.where((i) => i.category == 'must').length}',
            color: AppTheme.error,
          ),
          const SizedBox(height: 8),
          _SidebarStat(
            label: 'Should-Haves',
            value:
                '${_moscowItems.where((i) => i.category == 'should').length}',
            color: AppTheme.warning,
          ),
          const SizedBox(height: 8),
          _SidebarStat(
            label: 'Stages',
            value: '${_stageItems.length}',
            color: AppTheme.primary,
          ),
          const SizedBox(height: 8),
          _SidebarStat(
            label: 'Risk Flags',
            value:
                '${_riskItems.where((r) => r.severity == 'high').length} HIGH',
            color: AppTheme.error,
          ),
          const SizedBox(height: 8),
          _SidebarStat(
            label: 'Time Budget',
            value: '${_contractData['totalBudgetMinutes']} min',
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  void _handleMoscowAction(_MoscowItem item, String action) {
    // TODO: Connect to backend via Riverpod/Bloc
    HapticFeedback.selectionClick();
    setState(() {
      final index = _moscowItems.indexWhere((i) => i.id == item.id);
      if (index < 0) return;
      switch (action) {
        case 'accept':
          _moscowItems[index] = _MoscowItem(
            id: item.id,
            label: item.label,
            category: item.category,
            estimatedMinutes: item.estimatedMinutes,
            accepted: true,
            riskFlag: item.riskFlag,
          );
          break;
        case 'remove':
          _moscowItems[index] = _MoscowItem(
            id: item.id,
            label: item.label,
            category: 'wont',
            estimatedMinutes: item.estimatedMinutes,
            accepted: true,
            riskFlag: item.riskFlag,
          );
          break;
      }
    });
  }

  Widget _buildSynthesisShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.primary.withAlpha(60)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '> SYS.SYNTHESIS_RUNNING...',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            _FridayShimmerBar(width: double.infinity, height: 10),
            const SizedBox(height: 6),
            _FridayShimmerBar(width: 260, height: 10),
            const SizedBox(height: 6),
            _FridayShimmerBar(width: 200, height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSynthesisError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.errorMuted,
          border: Border.all(color: AppTheme.error),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '! SYNTHESIS_FAILED',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _synthesisError ?? 'AI synthesis request failed.',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() => _synthesisError = null);
                    _runSynthesis();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.primary),
                    ),
                    child: const Text(
                      '> RETRY',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() {
                    _synthesisError = null;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Text(
                      'SKIP_AI',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runSynthesis() async {
    if (!mounted) return;
    setState(() {
      _isSynthesizing = true;
      _synthesisError = null;
    });
    try {
      final projectId = ref.read(projectNotifierProvider).activeProject?.id;
      final repo = ref.read(aiRepositoryProvider);
      final result = await repo.synthesize({
        'project_id': projectId ?? 'demo',
        'contract': _contractData,
        'moscow_items': _moscowMaps,
      });
      if (!mounted) return;
      setState(() {
        _isSynthesizing = false;
        if (result.isSuccess) {
          final suggestions = result.data['suggestions'];
          if (suggestions != null) {
            _contractData['aiSuggestions'] = suggestions;
          }
          // Notify synthesis ready
          NotificationService.instance.showSynthesisReady();
        } else {
          _synthesisError = result.failure.message;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSynthesizing = false;
        _synthesisError = 'Connection error. Tap RETRY to try again.';
      });
    }
  }

  // _proceedToJudgement and _proceedToLock removed — navigation handled inline via buttons
}

class _MoscowItem {
  final String id;
  final String label;
  final String category;
  final int estimatedMinutes;
  final bool accepted;
  final bool riskFlag;

  const _MoscowItem({
    required this.id,
    required this.label,
    required this.category,
    required this.estimatedMinutes,
    required this.accepted,
    required this.riskFlag,
  });

  factory _MoscowItem.fromMap(Map<String, dynamic> map) {
    return _MoscowItem(
      id: map['id'] as String,
      label: map['label'] as String,
      category: map['category'] as String,
      estimatedMinutes: map['estimatedMinutes'] as int,
      accepted: map['accepted'] as bool,
      riskFlag: map['riskFlag'] as bool,
    );
  }
}

class _StageItem {
  final String id;
  final int position;
  final String title;
  final String description;
  final String definitionOfDone;
  final int estimatedMinutes;
  final bool accepted;

  const _StageItem({
    required this.id,
    required this.position,
    required this.title,
    required this.description,
    required this.definitionOfDone,
    required this.estimatedMinutes,
    required this.accepted,
  });

  factory _StageItem.fromMap(Map<String, dynamic> map) {
    return _StageItem(
      id: map['id'] as String,
      position: map['position'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      definitionOfDone: map['definitionOfDone'] as String,
      estimatedMinutes: map['estimatedMinutes'] as int,
      accepted: map['accepted'] as bool,
    );
  }
}

class _RiskItem {
  final String id;
  final String flag;
  final String severity;
  final String mitigation;

  const _RiskItem({
    required this.id,
    required this.flag,
    required this.severity,
    required this.mitigation,
  });

  factory _RiskItem.fromMap(Map<String, dynamic> map) {
    return _RiskItem(
      id: map['id'] as String,
      flag: map['flag'] as String,
      severity: map['severity'] as String,
      mitigation: map['mitigation'] as String,
    );
  }
}

class _SidebarStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SidebarStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            color: AppTheme.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

// ─── Shimmer Bar ─────────────────────────────────────────────────────────────

class _FridayShimmerBar extends StatefulWidget {
  final double width;
  final double height;

  const _FridayShimmerBar({required this.width, required this.height});

  @override
  State<_FridayShimmerBar> createState() => _FridayShimmerBarState();
}

class _FridayShimmerBarState extends State<_FridayShimmerBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(
      begin: 0.3,
      end: 0.7,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        color: AppTheme.primary.withAlpha((_anim.value * 80).toInt()),
      ),
    );
  }
}
