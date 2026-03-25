import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class VaultFilterBarWidget extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final Map<String, int> counts;

  const VaultFilterBarWidget({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.counts,
  });

  static const List<_FilterOption> _filters = [
    _FilterOption(key: 'all', label: 'ALL'),
    _FilterOption(key: 'concept', label: 'CONCEPT'),
    _FilterOption(key: 'how_it_works', label: 'HOW_IT_WORKS'),
    _FilterOption(key: 'implementation_approach', label: 'APPROACH'),
    _FilterOption(key: 'gotcha', label: 'GOTCHA'),
    _FilterOption(key: 'question', label: 'QUESTION'),
    _FilterOption(key: 'constraint', label: 'CONSTRAINT'),
    _FilterOption(key: 'reference', label: 'REFERENCE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.gridLine),
          bottom: BorderSide(color: AppTheme.gridLine),
        ),
        color: AppTheme.surface,
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _filters.length,
        separatorBuilder: (_, __) =>
            Container(width: 1, color: AppTheme.gridLine),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = selectedFilter == filter.key;
          final count = counts[filter.key] ?? 0;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onFilterChanged(filter.key);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: isSelected
                  ? AppTheme.primaryContainer
                  : Colors.transparent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    const Text(
                      '> ',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  Text(
                    filter.label,
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '($count)',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterOption {
  final String key;
  final String label;

  const _FilterOption({required this.key, required this.label});
}
