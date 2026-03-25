import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../core/di/injection.dart';
import '../providers/preferences_notifier.dart';
import '../../services/terminal_effects_service.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int _currentPage = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  final PageController _pageController = PageController();

  // Preferences
  int _pomodoroMinutes = 25;
  int _breakMinutes = 5;
  String _timezone = 'UTC';

  final List<_OnboardingPage> _pages = const [
    _OnboardingPage(
      title: 'WEEKEND_FORGE',
      subtitle: '// NOT A TIMER APP',
      body:
          'Weekend Forge is not a timer app.\nIt is a system.\n\nResearch. Judge. Build. Reflect.\nFour phases. Every week.',
      icon: '⚡',
    ),
    _OnboardingPage(
      title: 'THE_PHILOSOPHY',
      subtitle: '// HOW IT WORKS',
      body:
          'Research during the week.\nSynthesize and lock scope on Friday.\nExecute strictly over the weekend.\nReflect after completion.\n\nIf you follow the system,\nyou will ship something real every weekend.',
      icon: '🔒',
    ),
    _OnboardingPage(
      title: 'THE_PROMISE',
      subtitle: '// WHAT YOU GET',
      body:
          'An immutable Sprint Contract.\nA Judgement Day quality gate.\nA build log that cannot lie.\nA reflection that drives improvement.\n\nNo leaderboards. No competition.\nJust honest tracking and growth.',
      icon: '📋',
    ),
    _OnboardingPage(
      title: 'PREFERENCES',
      subtitle: '// CONFIGURE_SYSTEM',
      body: '',
      icon: '⚙️',
      isPreferences: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _pages.length - 1) {
      _animController.reset();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
      _animController.forward();
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    await ref.read(authRepositoryProvider).updatePreferences({
      'pomodoro_minutes': _pomodoroMinutes,
      'break_minutes': _breakMinutes,
      'timezone': _timezone,
    });
    ref.read(preferencesNotifierProvider.notifier).setTimerSettings(_pomodoroMinutes, _breakMinutes);
    await ref.read(preferencesNotifierProvider.notifier).completeOnboarding();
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
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return FadeTransition(
                          opacity: _fadeAnim,
                          child: _pages[index].isPreferences
                              ? _buildPreferencesPage()
                              : _buildContentPage(_pages[index]),
                        );
                      },
                    ),
                  ),
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          Text(
            '> WF_INIT',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          Row(
            children: List.generate(
              _pages.length,
              (i) => Container(
                width: i == _currentPage ? 20 : 6,
                height: 4,
                margin: const EdgeInsets.only(left: 4),
                color: i == _currentPage ? AppTheme.primary : AppTheme.border,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentPage(_OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Text(page.icon, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 24),
          Text(
            '[${page.title}]',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 18,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            page.subtitle,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 32),
          Container(height: 1, color: AppTheme.border),
          const SizedBox(height: 24),
          Text(
            page.body,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.8,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            '[PREFERENCES]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 18,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '// CONFIGURE_SYSTEM',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 1, color: AppTheme.border),
          const SizedBox(height: 20),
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 16),
          _buildTimezoneRow(),
        ],
      ),
    );
  }

  Widget _buildPrefRow({
    required String label,
    required String value,
    VoidCallback? onDecrease,
    VoidCallback? onIncrease,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 16,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildAdjBtn('-', onDecrease),
              const SizedBox(width: 8),
              _buildAdjBtn('+', onIncrease),
            ],
          ),
        ],
      ),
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
      'Australia/Sydney',
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TIMEZONE',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: timezones
                .map(
                  (tz) => GestureDetector(
                    onTap: () => setState(() => _timezone = tz),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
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
                          fontSize: 10,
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
      ),
    );
  }

  Widget _buildFooter() {
    final isLast = _currentPage == _pages.length - 1;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: GestureDetector(
        onTap: _nextPage,
        child: Container(
          width: double.infinity,
          height: 48,
          color: AppTheme.primary,
          child: Center(
            child: Text(
              isLast ? '> INITIALIZE_SYSTEM' : '> CONTINUE',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                color: AppTheme.background,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final String title;
  final String subtitle;
  final String body;
  final String icon;
  final bool isPreferences;
  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.icon,
    this.isPreferences = false,
  });
}