import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ReflectionAiInsightsWidget extends StatelessWidget {
  final Map<String, dynamic> insights;

  const ReflectionAiInsightsWidget({super.key, required this.insights});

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
            _buildSectionHeader(),
            const Divider(height: 1, color: AppTheme.glassBorder),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InsightBlock(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'What Shipped',
                    content: insights['whatShipped'] as String,
                    color: AppTheme.success,
                  ),
                  const SizedBox(height: 12),
                  _InsightBlock(
                    icon: Icons.cancel_outlined,
                    title: 'What Didn\'t Ship',
                    content: insights['whatDidnt'] as String,
                    color: AppTheme.error,
                  ),
                  const SizedBox(height: 12),
                  _InsightBlock(
                    icon: Icons.timer_outlined,
                    title: 'Where Time Actually Went',
                    content: insights['timeAnalysis'] as String,
                    color: AppTheme.warning,
                  ),
                  const SizedBox(height: 12),
                  _InsightBlock(
                    icon: Icons.insights_rounded,
                    title: 'Pattern Detected',
                    content: insights['patternDetected'] as String,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  _InsightBlock(
                    icon: Icons.arrow_forward_rounded,
                    title: 'Next Sprint Suggestion',
                    content: insights['nextSprintSuggestion'] as String,
                    color: AppTheme.researchColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppTheme.primary.withAlpha(31),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primary.withAlpha(64)),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 15,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Analysis',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'Generated from sprint data',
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
}

class _InsightBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const _InsightBlock({
    required this.icon,
    required this.title,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(38)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 7),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
