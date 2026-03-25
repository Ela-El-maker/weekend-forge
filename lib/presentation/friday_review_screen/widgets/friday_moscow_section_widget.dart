import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class FridayMoscowSectionWidget extends StatelessWidget {
  final List<dynamic> items;
  final void Function(dynamic item, String action) onItemAction;

  const FridayMoscowSectionWidget({
    super.key,
    required this.items,
    required this.onItemAction,
  });

  static const _categoryOrder = ['must', 'should', 'could', 'wont'];

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'must':
        return AppTheme.error;
      case 'should':
        return AppTheme.warning;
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
        return 'MUST HAVE';
      case 'should':
        return 'SHOULD HAVE';
      case 'could':
        return 'COULD HAVE';
      case 'wont':
        return 'WON\'T HAVE';
      default:
        return cat.toUpperCase();
    }
  }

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
                children: _categoryOrder.map((cat) {
                  final catItems = items
                      .where((i) => i.category == cat)
                      .toList();
                  if (catItems.isEmpty) return const SizedBox.shrink();
                  return _buildCategoryGroup(cat, catItems);
                }).toList(),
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
                '4',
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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MoSCoW Breakdown',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'What ships, what waits, what\'s cut',
                  style: TextStyle(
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

  Widget _buildCategoryGroup(String category, List<dynamic> catItems) {
    final color = _categoryColor(category);
    final label = _categoryLabel(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withAlpha(31),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: color.withAlpha(64)),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${catItems.length} item${catItems.length != 1 ? 's' : ''}',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...catItems.map((item) => _buildMoscowItem(item, color)),
        ],
      ),
    );
  }

  Widget _buildMoscowItem(dynamic item, Color categoryColor) {
    final hasRisk = item.riskFlag as bool;
    final isWont = item.category == 'wont';

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isWont
              ? AppTheme.surfaceVariant.withAlpha(128)
              : AppTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasRisk
                ? AppTheme.warning.withAlpha(77)
                : AppTheme.glassBorder,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label as String,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isWont ? AppTheme.textMuted : AppTheme.textPrimary,
                      decoration: isWont ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        size: 11,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '~${item.estimatedMinutes} min',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11,
                          color: AppTheme.textMuted,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (hasRisk) ...[
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 11,
                          color: AppTheme.warning,
                        ),
                        const SizedBox(width: 3),
                        const Text(
                          'Risk flagged',
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 11,
                            color: AppTheme.warning,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (!isWont)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ItemActionButton(
                    icon: Icons.south_rounded,
                    tooltip: 'Move down',
                    onTap: () => onItemAction(item, 'move_down'),
                  ),
                  const SizedBox(width: 4),
                  _ItemActionButton(
                    icon: Icons.remove_circle_outline_rounded,
                    tooltip: 'Remove',
                    onTap: () => onItemAction(item, 'remove'),
                    color: AppTheme.error,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ItemActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _ItemActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppTheme.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}
