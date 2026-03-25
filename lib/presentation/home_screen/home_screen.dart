import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../services/terminal_effects_service.dart';
import '../../core/di/injection.dart';
import './widgets/home_pattern_insight_widget.dart';
import './widgets/home_project_card_widget.dart';
import './widgets/home_stats_strip_widget.dart';
import './widgets/home_streak_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late List<Animation<double>> _itemAnimations;
  // _syncStatus removed — sync indicator not yet wired to UI

  final List<Map<String, dynamic>> _projectsMaps = [
    {
      'id': 'proj_001',
      'name': 'TCP Echo Server',
      'domain': 'networking',
      'tier': 'Tier 2',
      'phase': 'active',
      'readiness': 87,
      'sprintDay': 'Saturday',
      'stagesComplete': 3,
      'stagesTotal': 6,
      'hoursLeft': 2.5,
      'openQuestions': 0,
      'researchDayCurrent': 5,
      'researchDayTotal': 5,
      'lastActivity': '2h ago',
      'sprintTimeRemaining': '2h 28m',
    },
    {
      'id': 'proj_002',
      'name': 'In-Memory Key-Value Store',
      'domain': 'databases',
      'tier': 'Tier 2',
      'phase': 'synthesized',
      'readiness': 91,
      'sprintDay': 'This Friday',
      'stagesComplete': 0,
      'stagesTotal': 5,
      'hoursLeft': 5.0,
      'openQuestions': 2,
      'researchDayCurrent': 5,
      'researchDayTotal': 5,
      'lastActivity': '1d ago',
      'sprintTimeRemaining': '',
    },
    {
      'id': 'proj_003',
      'name': 'HTTP/1.1 Static Server',
      'domain': 'networking',
      'tier': 'Tier 3',
      'phase': 'researching',
      'readiness': 54,
      'sprintDay': 'Next Friday',
      'stagesComplete': 0,
      'stagesTotal': 7,
      'hoursLeft': 8.0,
      'openQuestions': 6,
      'researchDayCurrent': 3,
      'researchDayTotal': 5,
      'lastActivity': '4h ago',
      'sprintTimeRemaining': '',
    },
  ];

  late List<_ProjectModel> _projects;

  @override
  void initState() {
    super.initState();
    _projects = _projectsMaps.map(_ProjectModel.fromMap).toList();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _itemAnimations = List.generate(
      _projects.length + 3,
      (i) => Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: Interval(
            (i * 0.08).clamp(0.0, 0.7),
            ((i * 0.08) + 0.4).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    _entranceController.forward();
    _initSync();
  }

  Future<void> _initSync() async {
    await ref.read(backgroundSyncServiceProvider).init();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  String _dayContext() {
    final day = DateTime.now().weekday;
    switch (day) {
      case DateTime.monday:
        return 'MON // RESEARCH_WEEK_BEGINS';
      case DateTime.tuesday:
        return 'TUE // MID_WEEK_CAPTURE';
      case DateTime.wednesday:
        return 'WED // MID_WEEK_CAPTURE';
      case DateTime.thursday:
        return 'THU // BRIEF_GENERATES_TONIGHT';
      case DateTime.friday:
        return 'FRI // JUDGEMENT_DAY';
      case DateTime.saturday:
        return 'SAT // BUILD_DAY';
      case DateTime.sunday:
        return 'SUN // SHIP_AND_REFLECT';
      default:
        return '';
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
        child: ScanlineOverlay(
          opacity: 0.035,
          lineSpacing: 3,
          child: Column(
            children: [
              Expanded(
                child: isTablet
                    ? _buildTabletLayout(bottomPadding)
                    : _buildPhoneLayout(bottomPadding),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppNavigationWidget(
        currentIndex: 0,
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.homeScreen,
            AppRoutes.vaultScreen,
            AppRoutes.fridayReviewScreen,
            AppRoutes.sprintDashboardScreen,
            AppRoutes.reflectionScreen,
          ];
          if (index != 0) {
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
        SliverToBoxAdapter(child: _buildHeader()),
        SliverToBoxAdapter(
          child: _buildAnimated(0, const HomeStatsStripWidget()),
        ),
        SliverToBoxAdapter(child: _buildAnimated(1, const HomeStreakWidget())),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return _buildAnimated(
                index + 2,
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: HomeProjectCardWidget(
                    project: _projects[index],
                    onTap: () => _handleProjectTap(_projects[index]),
                  ),
                ),
              );
            }, childCount: _projects.length),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildAnimated(
            _projects.length + 2,
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: HomePatternInsightWidget(),
            ),
          ),
        ),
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
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(
                child: _buildAnimated(0, const HomeStatsStripWidget()),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.1,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildAnimated(
                      index + 1,
                      HomeProjectCardWidget(
                        project: _projects[index],
                        onTap: () => _handleProjectTap(_projects[index]),
                      ),
                    ),
                    childCount: _projects.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
            ],
          ),
        ),
        Container(width: 1, color: AppTheme.border),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: HomeStreakWidget(),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: HomePatternInsightWidget(),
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
              const Text(
                'WEEKENDFORGE',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  letterSpacing: 2.0,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.historyScreen),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    'HIST',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      color: AppTheme.textMuted,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.projectCreationScreen,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    border: Border.all(color: AppTheme.primary),
                  ),
                  child: const Text(
                    '[+ NEW]',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.profileScreen),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    '⚙',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _dayContext(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primaryContainer,
              border: Border.all(color: AppTheme.primary.withAlpha(80)),
            ),
            child: const Text(
              '> SYS.MISSION_CONSOLE // ACTIVE_PROJECTS: 3',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimated(int index, Widget child) {
    if (index >= _itemAnimations.length) return child;
    return AnimatedBuilder(
      animation: _itemAnimations[index],
      builder: (context, _) {
        final value = _itemAnimations[index].value;
        return Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
    );
  }

  void _handleProjectTap(_ProjectModel project) {
    HapticFeedback.lightImpact();
    switch (project.phase) {
      case 'active':
        Navigator.pushNamed(context, AppRoutes.sprintDashboardScreen);
        break;
      case 'synthesized':
        Navigator.pushNamed(context, AppRoutes.fridayReviewScreen);
        break;
      case 'locked':
        Navigator.pushNamed(context, AppRoutes.sprintDashboardScreen);
        break;
      default:
        Navigator.pushNamed(context, AppRoutes.vaultScreen);
    }
  }
}

class _ProjectModel {
  final String id;
  final String name;
  final String domain;
  final String tier;
  final String phase;
  final int readiness;
  final String sprintDay;
  final int stagesComplete;
  final int stagesTotal;
  final double hoursLeft;
  final int openQuestions;
  final int researchDayCurrent;
  final int researchDayTotal;
  final String lastActivity;
  final String sprintTimeRemaining;

  const _ProjectModel({
    required this.id,
    required this.name,
    required this.domain,
    required this.tier,
    required this.phase,
    required this.readiness,
    required this.sprintDay,
    required this.stagesComplete,
    required this.stagesTotal,
    required this.hoursLeft,
    required this.openQuestions,
    required this.researchDayCurrent,
    required this.researchDayTotal,
    required this.lastActivity,
    required this.sprintTimeRemaining,
  });

  factory _ProjectModel.fromMap(Map<String, dynamic> map) {
    return _ProjectModel(
      id: map['id'] as String,
      name: map['name'] as String,
      domain: map['domain'] as String,
      tier: map['tier'] as String,
      phase: map['phase'] as String,
      readiness: map['readiness'] as int,
      sprintDay: map['sprintDay'] as String,
      stagesComplete: map['stagesComplete'] as int,
      stagesTotal: map['stagesTotal'] as int,
      hoursLeft: (map['hoursLeft'] as num).toDouble(),
      openQuestions: map['openQuestions'] as int,
      researchDayCurrent: map['researchDayCurrent'] as int,
      researchDayTotal: map['researchDayTotal'] as int,
      lastActivity: map['lastActivity'] as String,
      sprintTimeRemaining: map['sprintTimeRemaining'] as String,
    );
  }
}
