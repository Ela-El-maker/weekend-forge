import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class SprintActionBarWidget extends StatelessWidget {
  final VoidCallback onStageDone;
  final VoidCallback onBlocked;
  final VoidCallback onEndSprint;

  const SprintActionBarWidget({
    super.key,
    required this.onStageDone,
    required this.onBlocked,
    required this.onEndSprint,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.heavyImpact();
                    onStageDone();
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.success.withAlpha(20),
                      border: Border.all(color: AppTheme.success),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check, size: 14, color: AppTheme.success),
                        SizedBox(width: 8),
                        Text(
                          '> STAGE_COMPLETE',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.success,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    onBlocked();
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.amber.withAlpha(15),
                      border: Border.all(color: AppTheme.amber.withAlpha(120)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '!',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.amber,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'BLOCKED',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.amber,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              onEndSprint();
            },
            child: Container(
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                border: Border.all(color: AppTheme.border),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.stop, size: 12, color: AppTheme.textMuted),
                  SizedBox(width: 6),
                  Text(
                    'END_SPRINT',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
