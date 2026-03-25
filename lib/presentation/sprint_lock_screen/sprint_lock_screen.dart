import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../providers/sprint_notifier.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/notification_service.dart';

class SprintLockScreen extends ConsumerStatefulWidget {
  const SprintLockScreen({super.key});

  @override
  ConsumerState<SprintLockScreen> createState() => _SprintLockScreenState();
}

class _SprintLockScreenState extends ConsumerState<SprintLockScreen>
    with SingleTickerProviderStateMixin {
  bool _confirmed = false;
  bool _isLocking = false;
  bool _locked = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  // Mock contract data — in production, passed via route arguments
  final Map<String, dynamic> _contract = {
    'objective':
        'Build a working TCP echo server in C that accepts connections and echoes data back',
    'mustHaveCount': 4,
    'stageCount': 6,
    'totalTimeBudget': '8h 00m',
    'plannedStart': 'Saturday 09:00',
    'successCriteria': 'nc connects, sends data, receives echo verbatim',
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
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
    super.dispose();
  }

  Future<void> _lockSprint() async {
    if (!_confirmed) return;
    HapticFeedback.heavyImpact();
    setState(() => _isLocking = true);

    // Attempt API lock via Notifier
    await ref.read(sprintNotifierProvider.notifier).lockContract();

    await Future.delayed(const Duration(milliseconds: 800));
    HapticFeedback.heavyImpact();

    if (!mounted) return;

    final sprintState = ref.read(sprintNotifierProvider);
    if (sprintState.error != null) {
      setState(() => _isLocking = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: ${sprintState.error}')));
      return;
    }

    setState(() {
      _isLocking = false;
      _locked = true;
    });

    // Send sprint start reminder notification
    await NotificationService.instance.showSprintStartReminder(
      'TCP Echo Server',
    );

    _animController.reset();
    _animController.forward();

    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sprintDashboardScreen,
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
              child: _locked ? _buildLockedState() : _buildLockConfirmation(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockConfirmation() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildHeader(),
            const SizedBox(height: 24),
            _buildContractSummary(),
            const SizedBox(height: 20),
            _buildImmutabilityWarning(),
            const SizedBox(height: 20),
            _buildConfirmCheckbox(),
            const Spacer(),
            _buildLockButton(),
            const SizedBox(height: 12),
            _buildCancelButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🔒 SPRINT_LOCK',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 20,
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '// CEREMONIAL_LOCK — IRREVERSIBLE',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppTheme.border),
      ],
    );
  }

  Widget _buildContractSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTRACT_SUMMARY',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          _buildContractRow('OBJECTIVE', _contract['objective'] as String),
          const SizedBox(height: 8),
          _buildContractRow(
            'SUCCESS_CRITERIA',
            _contract['successCriteria'] as String,
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppTheme.gridLine),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCell(
                  'MUST_HAVES',
                  '${_contract['mustHaveCount']}',
                ),
              ),
              Container(width: 1, height: 40, color: AppTheme.gridLine),
              Expanded(
                child: _buildStatCell('STAGES', '${_contract['stageCount']}'),
              ),
              Container(width: 1, height: 40, color: AppTheme.gridLine),
              Expanded(
                child: _buildStatCell(
                  'TIME_BUDGET',
                  _contract['totalTimeBudget'] as String,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: AppTheme.gridLine),
          const SizedBox(height: 12),
          _buildContractRow(
            'PLANNED_START',
            _contract['plannedStart'] as String,
          ),
        ],
      ),
    );
  }

  Widget _buildContractRow(String label, String value) {
    return Column(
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
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            color: AppTheme.textPrimary,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCell(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 16,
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
    );
  }

  Widget _buildImmutabilityWarning() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.warningMuted,
        border: Border.all(color: AppTheme.warning),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '!WARN ',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              'Once locked, this contract is IMMUTABLE.\nNo new features may be added.\nScope changes require explicit declaration.\nThis action cannot be undone.',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.warning,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmCheckbox() {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _confirmed = !_confirmed);
      },
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _confirmed ? AppTheme.primary : Colors.transparent,
              border: Border.all(
                color: _confirmed ? AppTheme.primary : AppTheme.border,
                width: 2,
              ),
            ),
            child: _confirmed
                ? const Icon(Icons.check, size: 14, color: AppTheme.background)
                : null,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'I understand this contract is final and immutable',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockButton() {
    final canLock = _confirmed && !_isLocking;
    return GestureDetector(
      onTap: canLock ? _lockSprint : null,
      child: Container(
        width: double.infinity,
        height: 56,
        color: canLock ? AppTheme.primary : AppTheme.primaryMuted,
        child: Center(
          child: _isLocking
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: AppTheme.background,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  '🔒 LOCK_SPRINT_CONTRACT',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: double.infinity,
        height: 40,
        decoration: BoxDecoration(border: Border.all(color: AppTheme.border)),
        child: const Center(
          child: Text(
            '> RETURN_TO_REVIEW',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockedState() {
    return ScaleTransition(
      scale: _scaleAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔒', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 24),
              const Text(
                'CONTRACT_LOCKED',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 22,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '// SPRINT_EXECUTION_AUTHORIZED',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Launching sprint dashboard...',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
