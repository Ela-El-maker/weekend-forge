import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class HomeStreakWidget extends StatelessWidget {
  const HomeStreakWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.amber.withAlpha(100), width: 1),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STREAK_STATUS',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text(
                    '4',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.amber,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'WEEKS',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.amber,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        'CONSECUTIVE',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 8,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'BEST: 6 // DO_NOT_BREAK',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildWeekGrid(),
        ],
      ),
    );
  }

  Widget _buildWeekGrid() {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final shipped = [true, true, true, true, true, true, false];
    return Row(
      children: List.generate(7, (i) {
        return Padding(
          padding: const EdgeInsets.only(left: 5),
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                color: shipped[i] ? AppTheme.amber : AppTheme.surfaceVariant,
              ),
              const SizedBox(height: 3),
              Text(
                days[i],
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 7,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
