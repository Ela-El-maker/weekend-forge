import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class HomeProjectCardWidget extends StatefulWidget {
  final dynamic project;
  final VoidCallback onTap;

  const HomeProjectCardWidget({
    super.key,
    required this.project,
    required this.onTap,
  });

  @override
  State<HomeProjectCardWidget> createState() => _HomeProjectCardWidgetState();
}

class _HomeProjectCardWidgetState extends State<HomeProjectCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  Color get _phaseColor {
    switch (widget.project.phase) {
      case 'active':
        return AppTheme.success;
      case 'synthesized':
        return AppTheme.amber;
      case 'locked':
        return AppTheme.primary;
      case 'researching':
        return AppTheme.researchColor;
      case 'completed':
        return AppTheme.textMuted;
      default:
        return AppTheme.textMuted;
    }
  }

  String get _phaseBadge {
    switch (widget.project.phase) {
      case 'active':
        return '[ACTIVE]';
      case 'synthesized':
        return '[BRIEF_READY]';
      case 'locked':
        return '[LOCKED]';
      case 'researching':
        return '[RESEARCHING]';
      case 'completed':
        return '[COMPLETED]';
      default:
        return '[UNKNOWN]';
    }
  }

  String get _ctaLabel {
    switch (widget.project.phase) {
      case 'active':
        return '> RESUME_SPRINT';
      case 'synthesized':
        return '> JUDGEMENT_DAY';
      case 'locked':
        return '> VIEW_PLAN';
      case 'researching':
        return '> ADD_RESEARCH';
      default:
        return '> VIEW';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.project.phase == 'active';
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _pressController.forward();
      },
      onTapUp: (_) {
        _pressController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) =>
            Transform.scale(scale: _scaleAnimation.value, child: child),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(
              color: isActive
                  ? AppTheme.success.withAlpha(150)
                  : AppTheme.border,
              width: isActive ? 1 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.success.withAlpha(20)
                      : AppTheme.surfaceVariant,
                  border: Border(bottom: BorderSide(color: AppTheme.gridLine)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.project.name.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? AppTheme.success
                              : AppTheme.textPrimary,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _phaseColor.withAlpha(20),
                        border: Border.all(color: _phaseColor.withAlpha(120)),
                      ),
                      child: Text(
                        _phaseBadge,
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: _phaseColor,
                          letterSpacing: 0.8,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Meta row
                    Row(
                      children: [
                        Text(
                          '${widget.project.domain.toUpperCase()} // ${widget.project.tier.toUpperCase()}',
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 9,
                            color: AppTheme.textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          widget.project.lastActivity,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 9,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Phase info
                    _buildPhaseInfo(),
                    const SizedBox(height: 10),
                    // Progress
                    _buildProgressBar(),
                    const SizedBox(height: 10),
                    // CTA
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: _phaseColor.withAlpha(20),
                          border: Border.all(color: _phaseColor.withAlpha(100)),
                        ),
                        child: Text(
                          _ctaLabel,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _phaseColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseInfo() {
    switch (widget.project.phase) {
      case 'active':
        return Row(
          children: [
            _InfoTag(
              label:
                  'STAGES: ${widget.project.stagesComplete}/${widget.project.stagesTotal}',
              color: AppTheme.success,
            ),
            const SizedBox(width: 8),
            _InfoTag(
              label: 'TIME: ${widget.project.sprintTimeRemaining}',
              color: AppTheme.amber,
            ),
          ],
        );
      case 'synthesized':
        return Row(
          children: [
            _InfoTag(label: 'BRIEF_READY', color: AppTheme.amber),
            const SizedBox(width: 8),
            _InfoTag(
              label: 'Q: ${widget.project.openQuestions}_OPEN',
              color: widget.project.openQuestions > 0
                  ? AppTheme.amber
                  : AppTheme.success,
            ),
          ],
        );
      case 'researching':
        return Row(
          children: [
            _InfoTag(
              label:
                  'DAY_${widget.project.researchDayCurrent}/${widget.project.researchDayTotal}',
              color: AppTheme.researchColor,
            ),
            const SizedBox(width: 8),
            _InfoTag(
              label: '${widget.project.openQuestions}_OPEN_Q',
              color: AppTheme.textSecondary,
            ),
          ],
        );
      case 'locked':
        return Row(
          children: [
            _InfoTag(
              label: 'SPRINT: ${widget.project.sprintDay.toUpperCase()}',
              color: AppTheme.primary,
            ),
            const SizedBox(width: 8),
            _InfoTag(
              label: '${widget.project.stagesTotal}_STAGES',
              color: AppTheme.textSecondary,
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildProgressBar() {
    double progress;
    Color progressColor;
    String label;
    String pct;

    if (widget.project.phase == 'active') {
      progress = widget.project.stagesComplete / widget.project.stagesTotal;
      progressColor = AppTheme.success;
      label = 'SPRINT_PROGRESS';
      pct =
          '${((widget.project.stagesComplete / widget.project.stagesTotal) * 100).round()}%';
    } else {
      progress = widget.project.readiness / 100.0;
      progressColor = AppTheme.researchColor;
      label = 'READINESS';
      pct = '${widget.project.readiness}%';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 8,
                color: AppTheme.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              pct,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                color: progressColor,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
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
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(color: progressColor),
          ),
        ),
      ],
    );
  }
}

class _InfoTag extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(15),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
