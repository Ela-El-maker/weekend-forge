import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class VaultCoveragePanelWidget extends StatefulWidget {
  final VoidCallback onDismiss;

  const VaultCoveragePanelWidget({super.key, required this.onDismiss});

  @override
  State<VaultCoveragePanelWidget> createState() =>
      _VaultCoveragePanelWidgetState();
}

class _VaultCoveragePanelWidgetState extends State<VaultCoveragePanelWidget> {
  bool _expanded = false;

  final List<Map<String, dynamic>> _coverageMaps = [
    {'category': 'CONCEPT', 'score': 80, 'status': 'strong'},
    {'category': 'HOW_IT_WORKS', 'score': 72, 'status': 'strong'},
    {'category': 'IMPLEMENTATION', 'score': 55, 'status': 'partial'},
    {'category': 'GOTCHAS', 'score': 40, 'status': 'weak'},
    {'category': 'CONSTRAINTS', 'score': 90, 'status': 'strong'},
    {'category': 'REFERENCES', 'score': 60, 'status': 'partial'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.researchColor.withAlpha(80)),
      ),
      child: Column(
        children: [_buildHeader(), if (_expanded) _buildBreakdown()],
      ),
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.researchColor.withAlpha(15),
          border: _expanded
              ? const Border(bottom: BorderSide(color: AppTheme.gridLine))
              : null,
        ),
        child: Row(
          children: [
            const Text(
              '> RESEARCH_COVERAGE',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.researchColor,
                letterSpacing: 0.8,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.researchColor.withAlpha(100),
                ),
              ),
              child: const Text(
                '54%',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.researchColor,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              _expanded ? Icons.remove : Icons.add,
              size: 14,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdown() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          ..._coverageMaps.map((item) => _buildCoverageRow(item)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.amber.withAlpha(15),
              border: Border.all(color: AppTheme.amber.withAlpha(80)),
            ),
            child: const Row(
              children: [
                Text(
                  '>> ',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.amber,
                  ),
                ),
                Expanded(
                  child: Text(
                    'TODAY: Add 2-3 entries about common TCP socket gotchas',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 10,
                      color: AppTheme.amber,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverageRow(Map<String, dynamic> item) {
    final score = item['score'] as int;
    final status = item['status'] as String;
    Color barColor;
    switch (status) {
      case 'strong':
        barColor = AppTheme.success;
        break;
      case 'partial':
        barColor = AppTheme.amber;
        break;
      default:
        barColor = AppTheme.error;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              item['category'] as String,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                color: AppTheme.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 4,
              color: AppTheme.surfaceVariant,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: score / 100,
                child: Container(color: barColor),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '$score%',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: barColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
