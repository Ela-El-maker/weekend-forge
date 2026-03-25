import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ReflectionStagesSummaryWidget extends StatelessWidget {
  final Map<String, dynamic> sprintData;

  const ReflectionStagesSummaryWidget({super.key, required this.sprintData});

  @override
  Widget build(BuildContext context) {
    final planned = sprintData['plannedStages'] as int;
    final completed = sprintData['completedStages'] as int;
    final simplified = sprintData['simplifiedStages'] as int;
    final waived = sprintData['waivedStages'] as int;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'STAGES',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _StageStat(
                  label: 'Planned',
                  value: '$planned',
                  color: AppTheme.textSecondary,
                ),
                _StageStat(
                  label: 'Completed',
                  value: '$completed',
                  color: AppTheme.success,
                ),
                _StageStat(
                  label: 'Simplified',
                  value: '$simplified',
                  color: AppTheme.warning,
                ),
                _StageStat(
                  label: 'Waived',
                  value: '$waived',
                  color: AppTheme.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(
                children: [
                  if (completed > 0)
                    Flexible(
                      flex: completed,
                      child: Container(height: 8, color: AppTheme.success),
                    ),
                  if (simplified > 0)
                    Flexible(
                      flex: simplified,
                      child: Container(height: 8, color: AppTheme.warning),
                    ),
                  if (waived > 0)
                    Flexible(
                      flex: waived,
                      child: Container(height: 8, color: AppTheme.textMuted),
                    ),
                  if (planned - completed - simplified - waived > 0)
                    Flexible(
                      flex: planned - completed - simplified - waived,
                      child: Container(
                        height: 8,
                        color: AppTheme.error.withAlpha(102),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Planned: ${sprintData['plannedMinutes']} min',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'Actual: ${sprintData['actualMinutes']} min',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        (sprintData['actualMinutes'] as int) >
                            (sprintData['plannedMinutes'] as int)
                        ? AppTheme.error
                        : AppTheme.success,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StageStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StageStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
