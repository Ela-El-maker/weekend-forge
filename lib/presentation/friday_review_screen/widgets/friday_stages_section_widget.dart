import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class FridayStagesSectionWidget extends StatelessWidget {
  final List<dynamic> stages;
  final int totalBudgetMinutes;

  const FridayStagesSectionWidget({
    super.key,
    required this.stages,
    required this.totalBudgetMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const Divider(height: 1, color: AppTheme.glassBorder),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...stages.asMap().entries.map(
                    (e) => _buildStageRow(e.value, e.key == stages.length - 1),
                  ),
                  const SizedBox(height: 8),
                  _buildTotalRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: const Center(
              child: Text(
                '5',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stage Plan',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${stages.length} stages · $totalBudgetMinutes min total',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageRow(dynamic stage, bool isLast) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(31),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary.withAlpha(64)),
                  ),
                  child: Center(
                    child: Text(
                      '${stage.position}',
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Container(width: 1, height: 32, color: AppTheme.glassBorder),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            stage.title as String,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${stage.estimatedMinutes}m',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stage.description as String,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 11,
                          color: AppTheme.success,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            stage.definitionOfDone as String,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              color: AppTheme.success,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTotalRow() {
    final totalEstimated = stages.fold<int>(
      0,
      (sum, s) => sum + (s.estimatedMinutes as int),
    );
    final overBudget = totalEstimated > totalBudgetMinutes;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: overBudget
            ? AppTheme.warning.withAlpha(20)
            : AppTheme.success.withAlpha(15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: overBudget
              ? AppTheme.warning.withAlpha(64)
              : AppTheme.success.withAlpha(51),
        ),
      ),
      child: Row(
        children: [
          Icon(
            overBudget
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            size: 14,
            color: overBudget ? AppTheme.warning : AppTheme.success,
          ),
          const SizedBox(width: 8),
          Text(
            'Estimated total: $totalEstimated min',
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const Spacer(),
          Text(
            overBudget
                ? '+${totalEstimated - totalBudgetMinutes} min over'
                : 'Within budget',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: overBudget ? AppTheme.warning : AppTheme.success,
            ),
          ),
        ],
      ),
    );
  }
}
