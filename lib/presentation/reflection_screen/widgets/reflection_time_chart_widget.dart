import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../theme/app_theme.dart';

class ReflectionTimeChartWidget extends StatefulWidget {
  final List<dynamic> stages;

  const ReflectionTimeChartWidget({super.key, required this.stages});

  @override
  State<ReflectionTimeChartWidget> createState() =>
      _ReflectionTimeChartWidgetState();
}

class _ReflectionTimeChartWidgetState extends State<ReflectionTimeChartWidget> {
  int _touchedGroupIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'TIME BY STAGE',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                Row(
                  children: [
                    _LegendDot(
                      color: AppTheme.primary.withAlpha(128),
                      label: 'Planned',
                    ),
                    const SizedBox(width: 12),
                    _LegendDot(color: AppTheme.success, label: 'Actual'),
                    const SizedBox(width: 12),
                    _LegendDot(color: AppTheme.warning, label: 'Overrun'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY:
                      widget.stages
                          .map((s) => (s.actual as int).toDouble())
                          .reduce((a, b) => a > b ? a : b) +
                      15,
                  barTouchData: BarTouchData(
                    touchCallback:
                        (FlTouchEvent event, BarTouchResponse? response) {
                          setState(() {
                            if (response?.spot != null &&
                                event is! FlTapUpEvent &&
                                event is! FlPanEndEvent) {
                              _touchedGroupIndex =
                                  response!.spot!.touchedBarGroupIndex;
                            } else {
                              _touchedGroupIndex = -1;
                            }
                          });
                        },
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: AppTheme.surfaceElevated,
                      tooltipRoundedRadius: 8,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final stage = widget.stages[groupIndex];
                        final label = rodIndex == 0 ? 'Planned' : 'Actual';
                        final value = rodIndex == 0
                            ? stage.planned
                            : stage.actual;
                        return BarTooltipItem(
                          '$label: ${value}m',
                          TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: rodIndex == 0
                                ? AppTheme.primary.withAlpha(204)
                                : AppTheme.success,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: 20,
                        getTitlesWidget: (value, meta) => Text(
                          '${value.toInt()}m',
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 10,
                            color: AppTheme.textMuted,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= widget.stages.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              widget.stages[index].name as String,
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 10,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: 20,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppTheme.glassBorder,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: widget.stages.asMap().entries.map((e) {
                    final stage = e.value;
                    final isOverrun =
                        (stage.actual as int) > (stage.planned as int);
                    final isTouched = e.key == _touchedGroupIndex;

                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: (stage.planned as int).toDouble(),
                          color: AppTheme.primary.withValues(
                            alpha: isTouched ? 0.7 : 0.4,
                          ),
                          width: 10,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: (stage.actual as int).toDouble(),
                          color: isOverrun
                              ? AppTheme.warning
                              : AppTheme.success,
                          width: 10,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
