import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_theme.dart';
import '../../../core/di/injection.dart';

class HomePatternInsightWidget extends ConsumerStatefulWidget {
  const HomePatternInsightWidget({super.key});

  @override
  ConsumerState<HomePatternInsightWidget> createState() =>
      _HomePatternInsightWidgetState();
}

class _HomePatternInsightWidgetState
    extends ConsumerState<HomePatternInsightWidget> {
  String _insight =
      'Setup stages consistently overrun by 18 min. Budget +20% next sprint.';
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPatterns();
  }

  Future<void> _loadPatterns() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await ref.read(historyRepositoryProvider).getPatterns();
      if (!mounted) return;
      if (result.isSuccess) {
        final pattern = result.data['top_insight'] as String?;
        if (pattern != null && pattern.isNotEmpty) {
          setState(() => _insight = pattern);
        }
      } else if (!result.isSuccess) {
        setState(() => _error = result.failure.message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Connection error.');
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.primary.withAlpha(80), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: AppTheme.primaryContainer,
            child: const Text(
              '> SYS.PATTERN_ANALYSIS // LAST_7_SPRINTS',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _isLoading
                ? _buildShimmer()
                : _error != null
                ? _buildError()
                : _buildInsight(),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ShimmerBar(width: double.infinity, height: 10),
        const SizedBox(height: 6),
        _ShimmerBar(width: 240, height: 10),
        const SizedBox(height: 6),
        _ShimmerBar(width: 180, height: 10),
      ],
    );
  }

  Widget _buildError() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '! $_error',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.error,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _loadPatterns,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.primary),
            ),
            child: const Text(
              '> RETRY',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsight() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '>>',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _insight,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppTheme.textPrimary,
              height: 1.6,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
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
        color: AppTheme.primary.withAlpha((_anim.value * 80).toInt()),
      ),
    );
  }
}
