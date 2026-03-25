import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class HomeStatsStripWidget extends StatelessWidget {
  const HomeStatsStripWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.gridLine),
          bottom: BorderSide(color: AppTheme.gridLine),
        ),
      ),
      child: Row(
        children: [
          _StatCell(label: 'SHIPPED', value: '7', color: AppTheme.success),
          Container(width: 1, height: 52, color: AppTheme.gridLine),
          _StatCell(label: 'THIS_MONTH', value: '2', color: AppTheme.primary),
          Container(width: 1, height: 52, color: AppTheme.gridLine),
          _StatCell(label: 'AVG_TIME', value: '4.8h', color: AppTheme.amber),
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        color: AppTheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
