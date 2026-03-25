import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ScopeTimeBreakdownWidget extends StatelessWidget {
  final List<dynamic> items;
  final int budgetMinutes;

  const ScopeTimeBreakdownWidget({
    super.key,
    required this.items,
    required this.budgetMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final mustMinutes = items
        .where((i) => i.category == 'must' && i.active)
        .fold<int>(0, (sum, i) => sum + (i.estimatedMinutes as int));
    final shouldMinutes = items
        .where((i) => i.category == 'should' && i.active)
        .fold<int>(0, (sum, i) => sum + (i.estimatedMinutes as int));
    final couldMinutes = items
        .where((i) => i.category == 'could' && i.active)
        .fold<int>(0, (sum, i) => sum + (i.estimatedMinutes as int));
    final totalActive = mustMinutes + shouldMinutes + couldMinutes;
    final overBudget = totalActive > budgetMinutes;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            color: AppTheme.surfaceVariant,
            child: const Text(
              '> TIME_BREAKDOWN',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                // Stacked bar
                if (totalActive > 0)
                  Row(
                    children: [
                      if (mustMinutes > 0)
                        Flexible(
                          flex: mustMinutes,
                          child: Container(height: 8, color: AppTheme.error),
                        ),
                      if (shouldMinutes > 0)
                        Flexible(
                          flex: shouldMinutes,
                          child: Container(height: 8, color: AppTheme.amber),
                        ),
                      if (couldMinutes > 0)
                        Flexible(
                          flex: couldMinutes,
                          child: Container(height: 8, color: AppTheme.primary),
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                _buildLegendRow('MUST_HAVE', mustMinutes, AppTheme.error),
                const SizedBox(height: 4),
                _buildLegendRow('SHOULD_HAVE', shouldMinutes, AppTheme.amber),
                const SizedBox(height: 4),
                _buildLegendRow('COULD_HAVE', couldMinutes, AppTheme.primary),
                Container(
                  height: 1,
                  color: AppTheme.gridLine,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL_ESTIMATED',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '${totalActive}m / ${budgetMinutes}m',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: overBudget ? AppTheme.error : AppTheme.success,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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

  Widget _buildLegendRow(String label, int minutes, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Text(
          '${minutes}m',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
