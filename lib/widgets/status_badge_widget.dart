import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ProjectPhase {
  researching,
  synthesized,
  judgement,
  locked,
  active,
  completed,
  reflected,
  abandoned,
}

enum StageStatus { pending, active, completed, simplified, waived }

class StatusBadgeWidget extends StatelessWidget {
  final String label;
  final Color color;
  final Color? textColor;
  final bool dot;
  final double? fontSize;

  const StatusBadgeWidget({
    super.key,
    required this.label,
    required this.color,
    this.textColor,
    this.dot = false,
    this.fontSize,
  });

  factory StatusBadgeWidget.phase(ProjectPhase phase) {
    final config = _phaseConfig(phase);
    return StatusBadgeWidget(label: config.$1, color: config.$2, dot: true);
  }

  factory StatusBadgeWidget.stage(StageStatus status) {
    final config = _stageConfig(status);
    return StatusBadgeWidget(label: config.$1, color: config.$2);
  }

  static (String, Color) _phaseConfig(ProjectPhase phase) {
    switch (phase) {
      case ProjectPhase.researching:
        return ('[RESEARCHING]', AppTheme.researchColor);
      case ProjectPhase.synthesized:
        return ('[BRIEF_READY]', AppTheme.warning);
      case ProjectPhase.judgement:
        return ('[JUDGEMENT]', AppTheme.warning);
      case ProjectPhase.locked:
        return ('[LOCKED]', AppTheme.primary);
      case ProjectPhase.active:
        return ('[ACTIVE]', AppTheme.success);
      case ProjectPhase.completed:
        return ('[COMPLETED]', AppTheme.success);
      case ProjectPhase.reflected:
        return ('[REFLECTED]', AppTheme.textMuted);
      case ProjectPhase.abandoned:
        return ('[ABANDONED]', AppTheme.error);
    }
  }

  static (String, Color) _stageConfig(StageStatus status) {
    switch (status) {
      case StageStatus.pending:
        return ('PENDING', AppTheme.textMuted);
      case StageStatus.active:
        return ('ACTIVE', AppTheme.primary);
      case StageStatus.completed:
        return ('DONE', AppTheme.success);
      case StageStatus.simplified:
        return ('SIMPLIFIED', AppTheme.warning);
      case StageStatus.waived:
        return ('WAIVED', AppTheme.textMuted);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        border: Border.all(color: color.withAlpha(120), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 4, height: 4, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: fontSize ?? 9,
              fontWeight: FontWeight.w700,
              color: textColor ?? color,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
