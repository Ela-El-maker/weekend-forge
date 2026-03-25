import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ReflectionHeaderWidget extends StatelessWidget {
  final Map<String, dynamic> sprintData;
  final int rating;
  final ValueChanged<int> onRatingChanged;

  const ReflectionHeaderWidget({
    super.key,
    required this.sprintData,
    required this.rating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final shipped = sprintData['mvpShipped'] as bool;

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
                '> POSTMORTEM_LOG',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
              const Spacer(),
              Text(
                sprintData['date'] as String,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (sprintData['projectName'] as String).toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: 1.0,
            ),
          ),
          Text(
            'SPRINT_#${sprintData['sprintNumber']}',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          // Result card
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: shipped
                  ? AppTheme.success.withAlpha(15)
                  : AppTheme.amber.withAlpha(15),
              border: Border.all(
                color: shipped
                    ? AppTheme.success.withAlpha(100)
                    : AppTheme.amber.withAlpha(100),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: shipped ? AppTheme.success : AppTheme.amber,
                    ),
                  ),
                  child: Text(
                    shipped ? '[MISSION_COMPLETED]' : '[PARTIAL_COMPLETION]',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: shipped ? AppTheme.success : AppTheme.amber,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    shipped
                        ? 'Working TCP echo server. nc validates all 4 criteria.'
                        : 'Core flow works. Some criteria not fully met.',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Quick stats
          Row(
            children: [
              _StatCell(
                label: 'FOCUS',
                value:
                    '${(sprintData['totalFocusMinutes'] as int) ~/ 60}h ${(sprintData['totalFocusMinutes'] as int) % 60}m',
                color: AppTheme.primary,
              ),
              Container(width: 1, height: 36, color: AppTheme.gridLine),
              _StatCell(
                label: 'INTERRUPTS',
                value: '${sprintData['interruptions']}',
                color: (sprintData['interruptions'] as int) > 3
                    ? AppTheme.amber
                    : AppTheme.textSecondary,
              ),
              Container(width: 1, height: 36, color: AppTheme.gridLine),
              _StatCell(
                label: 'SCOPE_CHANGES',
                value: '${sprintData['scopeChanges']}',
                color: AppTheme.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Rating
          const Text(
            'SPRINT_FEEL:',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(5, (i) {
              final isFilled = i < rating;
              return GestureDetector(
                onTap: () => onRatingChanged(i + 1),
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isFilled
                          ? AppTheme.amber.withAlpha(30)
                          : AppTheme.surfaceVariant,
                      border: Border.all(
                        color: isFilled ? AppTheme.amber : AppTheme.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        isFilled ? '*' : '_',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isFilled ? AppTheme.amber : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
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
