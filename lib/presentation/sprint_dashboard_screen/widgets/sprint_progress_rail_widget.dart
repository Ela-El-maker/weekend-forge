import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class SprintProgressRailWidget extends StatelessWidget {
  final List<dynamic> stages;
  final int currentIndex;
  final bool vertical;

  const SprintProgressRailWidget({
    super.key,
    required this.stages,
    required this.currentIndex,
    this.vertical = false,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.success;
      case 'active':
        return AppTheme.primary;
      case 'simplified':
        return AppTheme.amber;
      case 'waived':
        return AppTheme.textMuted;
      default:
        return AppTheme.surfaceVariant;
    }
  }

  String _statusChar(String status) {
    switch (status) {
      case 'completed':
        return 'X';
      case 'active':
        return '>';
      default:
        return '_';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (vertical) return _buildVertical();
    return _buildHorizontal();
  }

  Widget _buildHorizontal() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Text(
            'STAGES:',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: stages.asMap().entries.map((e) {
                final stage = e.value;
                final isLast = e.key == stages.length - 1;
                final color = _statusColor(stage.status as String);
                final isCurrent = e.key == currentIndex;
                final statusChar = _statusChar(stage.status as String);

                return Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Container(
                              width: isCurrent ? 24 : 18,
                              height: isCurrent ? 24 : 18,
                              decoration: BoxDecoration(
                                color: color.withAlpha(isCurrent ? 30 : 15),
                                border: Border.all(
                                  color: color,
                                  width: isCurrent ? 1.5 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  statusChar,
                                  style: TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: isCurrent ? 10 : 8,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${stage.position}',
                              style: TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 7,
                                color: isCurrent
                                    ? AppTheme.textSecondary
                                    : AppTheme.textMuted,
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            height: 1,
                            margin: const EdgeInsets.only(bottom: 14),
                            color: stage.status == 'completed'
                                ? AppTheme.success.withAlpha(80)
                                : AppTheme.gridLine,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVertical() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '> STAGE_MAP',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          ...stages.asMap().entries.map((e) {
            final stage = e.value;
            final isLast = e.key == stages.length - 1;
            final color = _statusColor(stage.status as String);
            final isCurrent = e.key == currentIndex;
            final statusChar = _statusChar(stage.status as String);

            return Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: color.withAlpha(isCurrent ? 30 : 15),
                        border: Border.all(
                          color: color,
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          statusChar,
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (stage.title as String).toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 10,
                              fontWeight: isCurrent
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: isCurrent
                                  ? AppTheme.textPrimary
                                  : AppTheme.textMuted,
                              letterSpacing: 0.3,
                            ),
                          ),
                          Text(
                            '${stage.estimatedMinutes}m',
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 8,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  Padding(
                    padding: const EdgeInsets.only(left: 13),
                    child: Container(
                      width: 1,
                      height: 14,
                      color: stage.status == 'completed'
                          ? AppTheme.success.withAlpha(80)
                          : AppTheme.gridLine,
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
