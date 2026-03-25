import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ScopeFeasibilityMeterWidget extends StatefulWidget {
  final double probability;
  final int totalMinutes;
  final int budgetMinutes;
  final int mustCount;
  final int shouldCount;

  const ScopeFeasibilityMeterWidget({
    super.key,
    required this.probability,
    required this.totalMinutes,
    required this.budgetMinutes,
    required this.mustCount,
    required this.shouldCount,
  });

  @override
  State<ScopeFeasibilityMeterWidget> createState() =>
      _ScopeFeasibilityMeterWidgetState();
}

class _ScopeFeasibilityMeterWidgetState
    extends State<ScopeFeasibilityMeterWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _progressAnimation = Tween<double>(
      begin: 0,
      end: widget.probability,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void didUpdateWidget(ScopeFeasibilityMeterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.probability != widget.probability) {
      _progressAnimation =
          Tween<double>(
            begin: _progressAnimation.value,
            end: widget.probability,
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
          );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _meterColor {
    if (widget.probability >= 0.8) return AppTheme.success;
    if (widget.probability >= 0.6) return AppTheme.amber;
    return AppTheme.error;
  }

  String get _meterLabel {
    if (widget.probability >= 0.8) return 'ACHIEVABLE';
    if (widget.probability >= 0.6) return 'TIGHT';
    return 'AT_RISK';
  }

  @override
  Widget build(BuildContext context) {
    final overBudget = widget.totalMinutes > widget.budgetMinutes;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: _meterColor.withAlpha(80)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: _meterColor.withAlpha(15),
              border: const Border(
                bottom: BorderSide(color: AppTheme.gridLine),
              ),
            ),
            child: Row(
              children: [
                Text(
                  '> COMPLETION_ESTIMATE',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _meterColor,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, _) => Text(
                    '${(_progressAnimation.value * 100).round()}% // $_meterLabel',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _meterColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Progress bar
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, _) => Column(
                    children: [
                      Container(
                        height: 16,
                        width: double.infinity,
                        color: AppTheme.surfaceVariant,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _progressAnimation.value.clamp(0.0, 1.0),
                          child: Container(color: _meterColor),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Stats grid
                Row(
                  children: [
                    _StatCell(
                      label: 'MUST_HAVE',
                      value: '${widget.mustCount}',
                      color: AppTheme.error,
                    ),
                    Container(width: 1, height: 40, color: AppTheme.gridLine),
                    _StatCell(
                      label: 'SHOULD_HAVE',
                      value: '${widget.shouldCount}',
                      color: AppTheme.amber,
                    ),
                    Container(width: 1, height: 40, color: AppTheme.gridLine),
                    _StatCell(
                      label: 'EST_TOTAL',
                      value: '${widget.totalMinutes}m',
                      color: overBudget ? AppTheme.error : AppTheme.success,
                    ),
                    Container(width: 1, height: 40, color: AppTheme.gridLine),
                    _StatCell(
                      label: 'BUDGET',
                      value: '${widget.budgetMinutes}m',
                      color: AppTheme.textSecondary,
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
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCell({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 7,
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
