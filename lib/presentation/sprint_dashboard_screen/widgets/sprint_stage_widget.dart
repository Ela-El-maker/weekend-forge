import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class SprintStageWidget extends StatelessWidget {
  final dynamic stage;
  final void Function(String itemId) onChecklistToggle;

  const SprintStageWidget({
    super.key,
    required this.stage,
    required this.onChecklistToggle,
  });

  int get _completedItems => (stage.checklistItems as List)
      .where((i) => i['completed'] == true)
      .length;
  int get _totalItems => (stage.checklistItems as List).length;

  @override
  Widget build(BuildContext context) {
    final overBudget =
        (stage.actualMinutes as int) > (stage.estimatedMinutes as int);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.primary.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStageHeader(overBudget),
          Container(height: 1, color: AppTheme.gridLine),
          _buildChecklist(),
          Container(height: 1, color: AppTheme.gridLine),
          _buildDefinitionOfDone(),
        ],
      ),
    );
  }

  Widget _buildStageHeader(bool overBudget) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(color: AppTheme.surfaceVariant),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.primary.withAlpha(100)),
                ),
                child: Text(
                  'STAGE_${stage.position}',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: overBudget
                        ? AppTheme.amber.withAlpha(120)
                        : AppTheme.border,
                  ),
                ),
                child: Text(
                  '${stage.actualMinutes}m / ${stage.estimatedMinutes}m',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: overBudget ? AppTheme.amber : AppTheme.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (stage.title as String).toUpperCase(),
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '$_completedItems/$_totalItems TASKS',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 3,
                  color: AppTheme.surfaceElevated,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _totalItems > 0
                        ? _completedItems / _totalItems
                        : 0,
                    child: Container(color: AppTheme.primary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChecklist() {
    final items = stage.checklistItems as List<Map<String, dynamic>>;
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: items.map((item) {
          final isCompleted = item['completed'] as bool;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChecklistToggle(item['id'] as String);
              },
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppTheme.primary.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                        color: isCompleted ? AppTheme.primary : AppTheme.border,
                        width: 1,
                      ),
                    ),
                    child: isCompleted
                        ? const Icon(
                            Icons.check,
                            size: 10,
                            color: AppTheme.primary,
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item['text'] as String,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: isCompleted
                            ? AppTheme.textMuted
                            : AppTheme.textPrimary,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppTheme.textMuted,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDefinitionOfDone() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          const Text(
            '>>',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.success,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'DONE_WHEN: ${stage.definitionOfDone}',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.success,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
