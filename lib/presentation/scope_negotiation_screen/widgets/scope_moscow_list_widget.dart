import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class ScopeMoscowListWidget extends StatelessWidget {
  final List<dynamic> items;
  final void Function(String id) onCut;
  final void Function(String id) onRestore;

  const ScopeMoscowListWidget({
    super.key,
    required this.items,
    required this.onCut,
    required this.onRestore,
  });

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'must':
        return AppTheme.error;
      case 'should':
        return AppTheme.amber;
      case 'could':
        return AppTheme.primary;
      case 'wont':
        return AppTheme.textMuted;
      default:
        return AppTheme.textMuted;
    }
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'must':
        return '[M]';
      case 'should':
        return '[S]';
      case 'could':
        return '[C]';
      case 'wont':
        return '[W]';
      default:
        return '[?]';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeItems = items
        .where((i) => i.active && i.category != 'wont')
        .toList();
    final cutItems = items
        .where((i) => !i.active || i.category == 'wont')
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: AppTheme.surfaceVariant,
            child: const Row(
              children: [
                Text(
                  '> ACTIVE_SCOPE',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          ...activeItems.map((item) => _buildActiveItem(item)),
          if (cutItems.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: AppTheme.surfaceVariant,
              child: const Row(
                children: [
                  Text(
                    '// CUT_PAYLOAD',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            ...cutItems.map((item) => _buildCutItem(item)),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveItem(dynamic item) {
    final color = _categoryColor(item.category as String);
    final catLabel = _categoryLabel(item.category as String);
    final hasRisk = item.riskFlag as bool;
    final isMust = item.category == 'must';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          left: BorderSide(color: color, width: 2),
          bottom: const BorderSide(color: AppTheme.gridLine),
        ),
      ),
      child: Row(
        children: [
          Text(
            catLabel,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label as String,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '~${item.estimatedMinutes}m',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (hasRisk) ...[
                      const SizedBox(width: 8),
                      const Text(
                        '!RISK',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.amber,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!isMust)
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onCut(item.id as String);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.error.withAlpha(120)),
                ),
                child: const Text(
                  'CUT',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.error,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCutItem(dynamic item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          left: BorderSide(color: AppTheme.textMuted, width: 2),
          bottom: BorderSide(color: AppTheme.gridLine),
        ),
      ),
      child: Row(
        children: [
          const Text(
            '[W]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.label as String,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.textMuted,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppTheme.textMuted,
                letterSpacing: 0.1,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onRestore(item.id as String);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.success.withAlpha(120)),
              ),
              child: const Text(
                'RESTORE',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.success,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
