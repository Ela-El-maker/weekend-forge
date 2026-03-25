import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../services/terminal_effects_service.dart';
import '../../core/di/injection.dart';
import './widgets/scope_feasibility_meter_widget.dart';
import './widgets/scope_lock_button_widget.dart';
import './widgets/scope_moscow_list_widget.dart';
import './widgets/scope_time_breakdown_widget.dart';

class ScopeNegotiationScreen extends ConsumerStatefulWidget {
  const ScopeNegotiationScreen({super.key});

  @override
  ConsumerState<ScopeNegotiationScreen> createState() =>
      _ScopeNegotiationScreenState();
}

class _ScopeNegotiationScreenState extends ConsumerState<ScopeNegotiationScreen>
    with SingleTickerProviderStateMixin {
  // TODO: Replace with Riverpod/Bloc for production
  late AnimationController _entranceController;
  bool _isLoading = true;
  // _syncStatus removed — sync indicator not shown in this screen

  final List<Map<String, dynamic>> _moscowMaps = [
    {
      'id': 'm001',
      'label': 'TCP socket creation and binding',
      'category': 'must',
      'estimatedMinutes': 20,
      'active': true,
      'riskFlag': false,
    },
    {
      'id': 'm002',
      'label': 'listen() + accept() loop',
      'category': 'must',
      'estimatedMinutes': 25,
      'active': true,
      'riskFlag': false,
    },
    {
      'id': 'm003',
      'label': 'recv()/send() echo loop with partial-read handling',
      'category': 'must',
      'estimatedMinutes': 40,
      'active': true,
      'riskFlag': true,
    },
    {
      'id': 'm004',
      'label': 'Clean disconnect and socket close',
      'category': 'must',
      'estimatedMinutes': 15,
      'active': true,
      'riskFlag': false,
    },
    {
      'id': 'm005',
      'label': 'Error handling for bind/listen failures',
      'category': 'should',
      'estimatedMinutes': 20,
      'active': true,
      'riskFlag': false,
    },
    {
      'id': 'm006',
      'label': 'Signal handler for SIGINT clean shutdown',
      'category': 'could',
      'estimatedMinutes': 25,
      'active': true,
      'riskFlag': false,
    },
    {
      'id': 'm007',
      'label': 'Multi-client support via fork()',
      'category': 'wont',
      'estimatedMinutes': 90,
      'active': false,
      'riskFlag': false,
    },
  ];

  late List<_ScopeItem> _items;

  int get _mustCount =>
      _items.where((i) => i.category == 'must' && i.active).length;
  int get _shouldCount =>
      _items.where((i) => i.category == 'should' && i.active).length;
  int get _totalActiveMinutes => _items
      .where((i) => i.active && i.category != 'wont')
      .fold(0, (sum, i) => sum + i.estimatedMinutes);
  final int _sprintBudgetMinutes = 270;

  double get _completionProbability {
    if (_totalActiveMinutes == 0) return 1.0;
    final ratio = _sprintBudgetMinutes / _totalActiveMinutes;
    return (ratio * 0.85).clamp(0.0, 1.0);
  }

  bool _glitchTrigger = false;

  @override
  void initState() {
    super.initState();
    _items = _moscowMaps.map(_ScopeItem.fromMap).toList();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    // Simulate loading scope data from local/API
    await Future.delayed(const Duration(milliseconds: 600));
    await ref.read(backgroundSyncServiceProvider).init();
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _cutItem(String id) {
    HapticFeedback.mediumImpact();
    setState(() {
      final index = _items.indexWhere((i) => i.id == id);
      if (index < 0) return;
      final item = _items[index];
      _items[index] = _ScopeItem(
        id: item.id,
        label: item.label,
        category: 'wont',
        estimatedMinutes: item.estimatedMinutes,
        active: false,
        riskFlag: item.riskFlag,
      );
      _glitchTrigger = !_glitchTrigger;
    });
  }

  void _restoreItem(String id) {
    HapticFeedback.lightImpact();
    setState(() {
      final index = _items.indexWhere((i) => i.id == id);
      if (index < 0) return;
      final item = _items[index];
      _items[index] = _ScopeItem(
        id: item.id,
        label: item.label,
        category: 'should',
        estimatedMinutes: item.estimatedMinutes,
        active: true,
        riskFlag: item.riskFlag,
      );
      _glitchTrigger = !_glitchTrigger;
    });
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
          child: GlitchTransition(
            trigger: _glitchTrigger,
            duration: const Duration(milliseconds: 300),
            child: Column(
              children: [
                Expanded(
                  child: _isLoading
                      ? _buildShimmerLoader()
                      : isTablet
                      ? _buildTabletLayout(bottomPadding)
                      : _buildPhoneLayout(bottomPadding),
                ),
              ],
            ),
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

  Widget _buildShimmerLoader() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TerminalShimmerLoader(label: 'LOADING_SCOPE_DATA', rowCount: 2),
          const SizedBox(height: 16),
          ...List.generate(
            5,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: TerminalShimmerCard(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneLayout(double bottomPadding) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(
          child: ScopeFeasibilityMeterWidget(
            probability: _completionProbability,
            totalMinutes: _totalActiveMinutes,
            budgetMinutes: _sprintBudgetMinutes,
            mustCount: _mustCount,
            shouldCount: _shouldCount,
          ),
        ),
        if (_completionProbability < 0.75)
          SliverToBoxAdapter(child: _buildRecommendationBanner()),
        SliverToBoxAdapter(
          child: ScopeMoscowListWidget(
            items: _items,
            onCut: _cutItem,
            onRestore: _restoreItem,
          ),
        ),
        SliverToBoxAdapter(
          child: ScopeTimeBreakdownWidget(
            items: _items,
            budgetMinutes: _sprintBudgetMinutes,
          ),
        ),
        SliverToBoxAdapter(
          child: ScopeLockButtonWidget(
            probability: _completionProbability,
            onLock: () {
              HapticFeedback.heavyImpact();
              _showLockConfirmation();
            },
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
      ],
    );
  }

  Widget _buildTabletLayout(double bottomPadding) {
    return Row(
      children: [
        Expanded(flex: 3, child: _buildPhoneLayout(bottomPadding)),
        Container(width: 1, color: AppTheme.glassBorder),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ScopeFeasibilityMeterWidget(
                  probability: _completionProbability,
                  totalMinutes: _totalActiveMinutes,
                  budgetMinutes: _sprintBudgetMinutes,
                  mustCount: _mustCount,
                  shouldCount: _shouldCount,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ScopeTimeBreakdownWidget(
                  items: _items,
                  budgetMinutes: _sprintBudgetMinutes,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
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
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    '<BACK',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '> SYS.SCOPE_LOCK // FRIDAY_REVIEW',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      'FINAL_CHECKPOINT_BEFORE_LOCK',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.amber.withAlpha(15),
        border: Border.all(color: AppTheme.amber.withAlpha(100)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '!',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.amber,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SCOPE_TIGHT',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.amber,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Est. completion: ${(_completionProbability * 100).round()}%. Consider cutting Should-Haves.',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLockConfirmation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _LockConfirmationSheet(
        mustCount: _mustCount,
        stageCount: 6,
        totalMinutes: _totalActiveMinutes,
        completionProbability: _completionProbability,
        onConfirm: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.sprintDashboardScreen);
        },
      ),
    );
  }
}

class _ScopeItem {
  final String id;
  final String label;
  final String category;
  final int estimatedMinutes;
  final bool active;
  final bool riskFlag;

  const _ScopeItem({
    required this.id,
    required this.label,
    required this.category,
    required this.estimatedMinutes,
    required this.active,
    required this.riskFlag,
  });

  factory _ScopeItem.fromMap(Map<String, dynamic> map) {
    return _ScopeItem(
      id: map['id'] as String,
      label: map['label'] as String,
      category: map['category'] as String,
      estimatedMinutes: map['estimatedMinutes'] as int,
      active: map['active'] as bool,
      riskFlag: map['riskFlag'] as bool,
    );
  }
}

class _LockConfirmationSheet extends StatelessWidget {
  final int mustCount;
  final int stageCount;
  final int totalMinutes;
  final double completionProbability;
  final VoidCallback onConfirm;

  const _LockConfirmationSheet({
    required this.mustCount,
    required this.stageCount,
    required this.totalMinutes,
    required this.completionProbability,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withAlpha(77)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withAlpha(38),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Padding(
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
              'LOCK THIS SPRINT?',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'TCP Echo Server',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _LockStat(label: 'Must-Haves', value: '$mustCount'),
                const SizedBox(width: 12),
                _LockStat(label: 'Stages', value: '$stageCount'),
                const SizedBox(width: 12),
                _LockStat(label: 'Budget', value: '${totalMinutes}m'),
                const SizedBox(width: 12),
                _LockStat(
                  label: 'Est. Complete',
                  value: '${(completionProbability * 100).round()}%',
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.warning.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.warning.withAlpha(51)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: AppTheme.warning,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'After locking, product features cannot be added. Scope is final.',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        color: AppTheme.warning,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onConfirm,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withAlpha(89),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_rounded,
                      size: 18,
                      color: AppTheme.textPrimary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Lock Sprint',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Center(
                child: Text(
                  'Not ready yet',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _LockStat extends StatelessWidget {
  final String label;
  final String value;

  const _LockStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
