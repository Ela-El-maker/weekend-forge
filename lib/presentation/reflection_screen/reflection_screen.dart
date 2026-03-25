import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../services/terminal_effects_service.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../services/pdf_export_service.dart';
import '../../core/di/injection.dart';
import '../providers/sprint_notifier.dart';
import './widgets/reflection_ai_insights_widget.dart';
import './widgets/reflection_commitment_widget.dart';
import './widgets/reflection_header_widget.dart';
import './widgets/reflection_stages_summary_widget.dart';
import './widgets/reflection_time_chart_widget.dart';

class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late AnimationController _entranceController;
  int _userRating = 4;
  String _commitment = '';
  bool _isFinalized = false;
  bool _isLoadingAI = false;
  String? _reflectionError;
  bool _isLoading = true;

  final Map<String, dynamic> _sprintData = {
    'projectName': 'TCP Echo Server',
    'sprintNumber': 1,
    'date': 'Saturday, March 21, 2026',
    'totalFocusMinutes': 247,
    'totalBreakMinutes': 35,
    'interruptions': 3,
    'scopeChanges': 1,
    'mvpShipped': true,
    'plannedStages': 6,
    'completedStages': 5,
    'simplifiedStages': 1,
    'waivedStages': 0,
    'plannedMinutes': 270,
    'actualMinutes': 247,
  };

  final List<Map<String, dynamic>> _stageTimeMaps = [
    {'name': 'Setup', 'planned': 20, 'actual': 22, 'status': 'completed'},
    {'name': 'Socket', 'planned': 30, 'actual': 28, 'status': 'completed'},
    {'name': 'Accept', 'planned': 25, 'actual': 31, 'status': 'completed'},
    {'name': 'Echo', 'planned': 50, 'actual': 68, 'status': 'simplified'},
    {'name': 'Errors', 'planned': 25, 'actual': 22, 'status': 'completed'},
    {'name': 'Testing', 'planned': 30, 'actual': 30, 'status': 'completed'},
  ];

  // NOT final — mutated by AI reflection response
  Map<String, dynamic> _aiInsightsData = {
    'whatShipped':
        'Working TCP echo server in C. Accepts connections on port 8080. nc localhost 8080 echoes all input verbatim. Handles partial recv() reads correctly. Tested with 4 distinct inputs including multi-line and rapid input.',
    'whatDidnt':
        'SIGINT signal handler was cut from scope. Partial-read loop took 18 minutes longer than estimated — this was the main overrun.',
    'timeAnalysis':
        'Echo Logic stage overran by 18 minutes. The partial recv() loop was harder to reason about than expected. All other stages were within 3 minutes of estimate. Total was 23 minutes under budget.',
    'patternDetected':
        'This is your first sprint. No pattern yet. After 3+ sprints, the system will identify your recurring estimation and execution patterns.',
    'nextSprintSuggestion':
        'Add 20% buffer to any stage involving protocol parsing or I/O loops. Your instinct on socket setup and error handling is accurate — trust those estimates.',
  };

  late List<_StageTimeModel> _stageTimeData;

  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _stageTimeData = _stageTimeMaps.map(_StageTimeModel.fromMap).toList();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    await ref.read(backgroundSyncServiceProvider).init();
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) setState(() => _isLoading = false);
    _loadAIReflection();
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
                        label: 'LOADING_REFLECTION_DATA',
                        count: 4,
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
        currentIndex: 4,
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.homeScreen,
            AppRoutes.vaultScreen,
            AppRoutes.fridayReviewScreen,
            AppRoutes.sprintDashboardScreen,
            AppRoutes.reflectionScreen,
          ];
          if (index != 4) {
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
        SliverToBoxAdapter(
          child: ReflectionHeaderWidget(
            sprintData: _sprintData,
            rating: _userRating,
            onRatingChanged: (r) => setState(() => _userRating = r),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildAnimated(
            0,
            ReflectionStagesSummaryWidget(sprintData: _sprintData),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildAnimated(
            1,
            ReflectionTimeChartWidget(stages: _stageTimeData),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildAnimated(
            2,
            _isLoadingAI
                ? _buildAIShimmer()
                : _reflectionError != null
                ? _buildErrorBanner()
                : ReflectionAiInsightsWidget(insights: _aiInsightsData),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildAnimated(
            3,
            ReflectionCommitmentWidget(
              commitment: _commitment,
              onCommitmentChanged: (c) => setState(() => _commitment = c),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildAnimated(4, _buildExportButton())),
        SliverToBoxAdapter(child: _buildAnimated(5, _buildFinalizeButton())),
        SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
      ],
    );
  }

  Widget _buildTabletLayout(double bottomPadding) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: ReflectionHeaderWidget(
                  sprintData: _sprintData,
                  rating: _userRating,
                  onRatingChanged: (r) => setState(() => _userRating = r),
                ),
              ),
              SliverToBoxAdapter(
                child: ReflectionStagesSummaryWidget(sprintData: _sprintData),
              ),
              SliverToBoxAdapter(
                child: ReflectionTimeChartWidget(stages: _stageTimeData),
              ),
              SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
            ],
          ),
        ),
        Container(width: 1, color: AppTheme.glassBorder),
        Expanded(
          flex: 2,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _isLoadingAI
                    ? _buildAIShimmer()
                    : _reflectionError != null
                    ? _buildErrorBanner()
                    : ReflectionAiInsightsWidget(insights: _aiInsightsData),
              ),
              SliverToBoxAdapter(
                child: ReflectionCommitmentWidget(
                  commitment: _commitment,
                  onCommitmentChanged: (c) => setState(() => _commitment = c),
                ),
              ),
              SliverToBoxAdapter(child: _buildFinalizeButton()),
              SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimated(int index, Widget child) {
    final delay = index * 0.1;
    final end = (delay + 0.4).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(delay, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) => Transform.translate(
        offset: Offset(0, 20 * (1 - anim.value)),
        child: Opacity(opacity: anim.value, child: child),
      ),
    );
  }

  Widget _buildAIShimmer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBar(width: 160, height: 12),
            const SizedBox(height: 12),
            _ShimmerBar(width: double.infinity, height: 10),
            const SizedBox(height: 6),
            _ShimmerBar(width: double.infinity, height: 10),
            const SizedBox(height: 6),
            _ShimmerBar(width: 220, height: 10),
            const SizedBox(height: 16),
            _ShimmerBar(width: 140, height: 12),
            const SizedBox(height: 12),
            _ShimmerBar(width: double.infinity, height: 10),
            const SizedBox(height: 6),
            _ShimmerBar(width: 200, height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
              '! REFLECTION_AI_ERROR',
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
              _reflectionError ?? 'Failed to load AI reflection.',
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
                    setState(() => _reflectionError = null);
                    _loadAIReflection();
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
                  onTap: () => setState(() => _reflectionError = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Text(
                      'USE_DEFAULTS',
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

  Widget _buildFinalizeButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: GestureDetector(
        onTap: () {
          if (_commitment.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'ERROR: COMMITMENT_REQUIRED before finalizing',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
                backgroundColor: AppTheme.amber,
                behavior: SnackBarBehavior.floating,
              ),
            );
            return;
          }
          HapticFeedback.heavyImpact();
          _finalizeReflection();
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.homeScreen,
            (route) => false,
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: (_isFinalized ? AppTheme.success : AppTheme.primary)
                .withAlpha(20),
            border: Border.all(
              color: _isFinalized ? AppTheme.success : AppTheme.primary,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isFinalized ? Icons.check : Icons.flag_rounded,
                size: 14,
                color: _isFinalized ? AppTheme.success : AppTheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                _isFinalized ? '> REPORT_FINALIZED' : '> COMMIT_TO_HISTORY',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _isFinalized ? AppTheme.success : AppTheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: GestureDetector(
        onTap: _isExporting ? null : _exportPdf,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.amber.withAlpha(15),
            border: Border.all(
              color: _isExporting
                  ? AppTheme.amber.withAlpha(80)
                  : AppTheme.amber,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _isExporting
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        color: AppTheme.amber,
                        strokeWidth: 1.5,
                      ),
                    )
                  : const Icon(
                      Icons.download_rounded,
                      size: 14,
                      color: AppTheme.amber,
                    ),
              const SizedBox(width: 8),
              Text(
                _isExporting ? '> GENERATING_PDF...' : '> EXPORT_REPORT',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _isExporting
                      ? AppTheme.amber.withAlpha(120)
                      : AppTheme.amber,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadAIReflection() async {
    if (!mounted) return;
    setState(() {
      _isLoadingAI = true;
      _reflectionError = null;
    });
    final sprintId = ref.read(sprintNotifierProvider).activeSprint?.id;
    if (sprintId != null) {
      try {
        final repo = ref.read(aiRepositoryProvider);
        final result = await repo.reflect({
          'sprint_id': sprintId,
          'sprint_data': _sprintData,
          'stage_times': _stageTimeMaps,
        });
        if (!mounted) return;
        if (result.isSuccess) {
          final data = result.data;
          setState(() {
            _aiInsightsData = Map<String, dynamic>.from(_aiInsightsData);
            _aiInsightsData['whatShipped'] =
                data['what_shipped'] ?? _aiInsightsData['whatShipped'];
            _aiInsightsData['whatDidnt'] =
                data['what_didnt'] ?? _aiInsightsData['whatDidnt'];
            _aiInsightsData['timeAnalysis'] =
                data['time_analysis'] ?? _aiInsightsData['timeAnalysis'];
          });
        } else if (!result.isSuccess) {
          setState(() => _reflectionError = result.failure.message);
        }
      } catch (e) {
        if (!mounted) return;
        setState(
          () => _reflectionError = 'Connection error. Tap RETRY to try again.',
        );
      }
    }
    if (!mounted) return;
    setState(() => _isLoadingAI = false);
  }

  Future<void> _finalizeReflection() async {
    if (_commitment.isEmpty) return;
    final sprintId = ref.read(sprintNotifierProvider).activeSprint?.id;
    if (sprintId != null) {
      await ref
          .read(sprintNotifierProvider.notifier)
          .updateSprintStatus('completed');
    }
    setState(() => _isFinalized = true);
  }

  Future<void> _exportPdf() async {
    if (_isExporting) return;
    HapticFeedback.mediumImpact();
    setState(() => _isExporting = true);
    try {
      await PdfExportService.instance.exportReflectionPdf(
        sprintData: _sprintData,
        aiInsights: _aiInsightsData,
        stageTimes: _stageTimeMaps,
        userRating: _userRating,
        commitment: _commitment,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'EXPORT_FAILED: Could not generate PDF',
              style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }
}

// ─── Shimmer Bar ─────────────────────────────────────────────────────────────

class _ShimmerBar extends StatefulWidget {
  final double width;
  final double height;

  const _ShimmerBar({required this.width, required this.height});

  @override
  State<_ShimmerBar> createState() => _ShimmerBarState();
}

class _ShimmerBarState extends State<_ShimmerBar>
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
        decoration: BoxDecoration(
          color: AppTheme.primary.withAlpha((_anim.value * 80).toInt()),
          border: Border.all(
            color: AppTheme.primary.withAlpha((_anim.value * 40).toInt()),
          ),
        ),
      ),
    );
  }
}

// ─── Stage Time Model ────────────────────────────────────────────────────────

class _StageTimeModel {
  final String name;
  final int planned;
  final int actual;
  final String status;

  const _StageTimeModel({
    required this.name,
    required this.planned,
    required this.actual,
    required this.status,
  });

  factory _StageTimeModel.fromMap(Map<String, dynamic> map) {
    return _StageTimeModel(
      name: map['name'] as String,
      planned: map['planned'] as int,
      actual: map['actual'] as int,
      status: map['status'] as String,
    );
  }
}
