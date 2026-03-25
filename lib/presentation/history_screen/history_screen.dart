import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../core/di/injection.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/pdf_export_service.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  List<Map<String, dynamic>> _sprints = [];
  late AnimationController _animController;
  bool _isExporting = false;

  // Chart metric toggle: 0 = completion%, 1 = avg stage time, 2 = time accuracy
  int _activeMetric = 0;

  // Mock data for offline/demo
  final List<Map<String, dynamic>> _mockSprints = [
    {
      'id': 'sp_001',
      'projectName': 'TCP Echo Server',
      'status': 'completed',
      'objective': 'Build a working TCP echo server in C',
      'startedAt': '2025-01-18T09:00:00Z',
      'completedAt': '2025-01-19T17:30:00Z',
      'plannedMinutes': 480,
      'actualMinutes': 510,
      'stagesCompleted': 6,
      'stagesTotal': 6,
      'shipped': true,
      'reflectionRating': 4,
      'lastLesson': 'Partial-read handling is always needed in TCP',
    },
    {
      'id': 'sp_002',
      'projectName': 'In-Memory Key-Value Store',
      'status': 'completed',
      'objective': 'Build a Redis-like KV store with GET/SET/DEL',
      'startedAt': '2025-01-11T09:00:00Z',
      'completedAt': '2025-01-12T18:00:00Z',
      'plannedMinutes': 480,
      'actualMinutes': 490,
      'stagesCompleted': 5,
      'stagesTotal': 5,
      'shipped': true,
      'reflectionRating': 5,
      'lastLesson': 'Hash table collision handling is simpler than expected',
    },
    {
      'id': 'sp_003',
      'projectName': 'HTTP/1.1 Static Server',
      'status': 'active',
      'objective': 'Serve static files over HTTP/1.1',
      'startedAt': '2025-01-25T09:00:00Z',
      'completedAt': null,
      'plannedMinutes': 480,
      'actualMinutes': 0,
      'stagesCompleted': 2,
      'stagesTotal': 7,
      'shipped': false,
      'reflectionRating': 0,
      'lastLesson': '',
    },
  ];

  // Mock chart data for 12 sprints (most recent last)
  final List<Map<String, dynamic>> _chartData = [
    {
      'sprint': 'S1',
      'completion': 72.0,
      'avgStageTime': 68.0,
      'timeAccuracy': 81.0,
    },
    {
      'sprint': 'S2',
      'completion': 85.0,
      'avgStageTime': 72.0,
      'timeAccuracy': 88.0,
    },
    {
      'sprint': 'S3',
      'completion': 60.0,
      'avgStageTime': 95.0,
      'timeAccuracy': 65.0,
    },
    {
      'sprint': 'S4',
      'completion': 90.0,
      'avgStageTime': 60.0,
      'timeAccuracy': 92.0,
    },
    {
      'sprint': 'S5',
      'completion': 78.0,
      'avgStageTime': 80.0,
      'timeAccuracy': 75.0,
    },
    {
      'sprint': 'S6',
      'completion': 95.0,
      'avgStageTime': 55.0,
      'timeAccuracy': 96.0,
    },
    {
      'sprint': 'S7',
      'completion': 68.0,
      'avgStageTime': 88.0,
      'timeAccuracy': 70.0,
    },
    {
      'sprint': 'S8',
      'completion': 82.0,
      'avgStageTime': 74.0,
      'timeAccuracy': 84.0,
    },
    {
      'sprint': 'S9',
      'completion': 91.0,
      'avgStageTime': 62.0,
      'timeAccuracy': 90.0,
    },
    {
      'sprint': 'S10',
      'completion': 75.0,
      'avgStageTime': 82.0,
      'timeAccuracy': 78.0,
    },
    {
      'sprint': 'S11',
      'completion': 100.0,
      'avgStageTime': 50.0,
      'timeAccuracy': 98.0,
    },
    {
      'sprint': 'S12',
      'completion': 88.0,
      'avgStageTime': 66.0,
      'timeAccuracy': 87.0,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadHistory();
    _initSync();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _initSync() async {
    await ref.read(backgroundSyncServiceProvider).init();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });
    final repo = ref.read(historyRepositoryProvider);
    final result = await repo.getHistory();
    if (result.isSuccess && result.data.isNotEmpty) {
      setState(() {
        _sprints = result.data
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _sprints = _mockSprints;
        _isLoading = false;
      });
    }
    _animController.forward();
  }

  Future<void> _exportHistoryPdf() async {
    if (_isExporting || _sprints.isEmpty) return;
    HapticFeedback.mediumImpact();
    setState(() => _isExporting = true);
    try {
      await PdfExportService.instance.exportHistoryPdf(sprints: _sprints);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'EXPORT_FAILED: Could not generate PDF',
              style: TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          ScanlineOverlay(
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(),
                  _buildStats(),
                  Expanded(
                    child: _isLoading
                        ? TerminalShimmerList(
                            label: 'LOADING_SPRINT_HISTORY',
                            count: 3,
                          )
                        : _sprints.isEmpty
                        ? TerminalEmptyState(
                            systemLabel: 'SPRINT_HISTORY // NO_RECORDS_FOUND',
                            message:
                                'No sprint records found.\nComplete your first sprint to see it logged here.',
                            asciiLines: const [
                              '  ┌──────────────────────────────┐',
                              '  │  SPRINT_LOG: EMPTY           │',
                              '  │  COMPLETED: 0                │',
                              '  │  STATUS: NO_HISTORY_YET      │',
                              '  └──────────────────────────────┘',
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              _buildSprintMetricsChart(),
                              const SizedBox(height: 16),
                              ..._sprints.asMap().entries.map(
                                (e) => _buildSprintCard(e.value, e.key),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: MainShell.buildNavBar(context, 4),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          const Text(
            '[SPRINT_HISTORY]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _isExporting ? null : _exportHistoryPdf,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.amber.withAlpha(15),
                border: Border.all(
                  color: _isExporting
                      ? AppTheme.amber.withAlpha(80)
                      : AppTheme.amber,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _isExporting
                      ? const SizedBox(
                          width: 10,
                          height: 10,
                          child: CircularProgressIndicator(
                            color: AppTheme.amber,
                            strokeWidth: 1.5,
                          ),
                        )
                      : const Icon(
                          Icons.download_rounded,
                          size: 11,
                          color: AppTheme.amber,
                        ),
                  const SizedBox(width: 4),
                  Text(
                    _isExporting ? 'EXPORTING...' : 'EXPORT',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: _isExporting
                          ? AppTheme.amber.withAlpha(120)
                          : AppTheme.amber,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _loadHistory,
            child: const Text(
              '[REFRESH]',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final completed = _sprints.where((s) => s['status'] == 'completed').length;
    final shipped = _sprints.where((s) => s['shipped'] == true).length;
    final avgRating = _sprints.isEmpty
        ? 0.0
        : _sprints
                  .where((s) => (s['reflectionRating'] as int? ?? 0) > 0)
                  .fold(
                    0.0,
                    (sum, s) => sum + (s['reflectionRating'] as int? ?? 0),
                  ) /
              (_sprints
                  .where((s) => (s['reflectionRating'] as int? ?? 0) > 0)
                  .length
                  .clamp(1, 999));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(child: _buildStatCell('TOTAL', '${_sprints.length}')),
          Container(width: 1, height: 32, color: AppTheme.gridLine),
          Expanded(child: _buildStatCell('COMPLETED', '$completed')),
          Container(width: 1, height: 32, color: AppTheme.gridLine),
          Expanded(child: _buildStatCell('SHIPPED', '$shipped')),
          Container(width: 1, height: 32, color: AppTheme.gridLine),
          Expanded(
            child: _buildStatCell('AVG_RATING', avgRating.toStringAsFixed(1)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCell(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 18,
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 8,
            color: AppTheme.textMuted,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSprintMetricsChart() {
    final metrics = [
      {'key': 'completion', 'label': 'COMPLETION_%', 'color': AppTheme.primary},
      {
        'key': 'avgStageTime',
        'label': 'AVG_STAGE_TIME',
        'color': AppTheme.amber,
      },
      {
        'key': 'timeAccuracy',
        'label': 'TIME_ACCURACY_%',
        'color': const Color(0xFF00BFFF),
      },
    ];

    final activeKey = metrics[_activeMetric]['key'] as String;
    final activeColor = metrics[_activeMetric]['color'] as Color;

    final spots = _chartData.asMap().entries.map((e) {
      final val = (e.value[activeKey] as double?) ?? 0.0;
      return FlSpot(e.key.toDouble(), val);
    }).toList();

    final maxY = activeKey == 'avgStageTime' ? 120.0 : 100.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '// SPRINT_METRICS',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              const Text(
                'LAST 12 SPRINTS',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 8,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Metric toggle tabs
          Row(
            children: metrics.asMap().entries.map((entry) {
              final isActive = _activeMetric == entry.key;
              final color = entry.value['color'] as Color;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeMetric = entry.key),
                  child: Container(
                    margin: EdgeInsets.only(
                      right: entry.key < metrics.length - 1 ? 4 : 0,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive
                          ? color.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                        color: isActive ? color : AppTheme.border,
                      ),
                    ),
                    child: Text(
                      entry.value['label'] as String,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 7,
                        fontWeight: isActive
                            ? FontWeight.w700
                            : FontWeight.normal,
                        color: isActive ? color : AppTheme.textMuted,
                        letterSpacing: 0.3,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Line chart
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 11,
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY == 120.0 ? 30 : 25,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: AppTheme.gridLine, strokeWidth: 1),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: AppTheme.border, width: 1),
                    left: BorderSide(color: AppTheme.border, width: 1),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: maxY == 120.0 ? 30 : 25,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 7,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 20,
                      interval: 2,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= _chartData.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _chartData[idx]['sprint'] as String,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 7,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: activeColor,
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, bar, index) =>
                          FlDotCirclePainter(
                            radius: 3,
                            color: activeColor,
                            strokeWidth: 1,
                            strokeColor: AppTheme.background,
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: activeColor.withAlpha(20),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AppTheme.surface,
                    tooltipBorder: const BorderSide(color: AppTheme.border),
                    getTooltipItems: (touchedSpots) => touchedSpots
                        .map(
                          (s) => LineTooltipItem(
                            '${_chartData[s.x.toInt()]['sprint']}\n${s.y.toStringAsFixed(1)}${activeKey == 'avgStageTime' ? 'm' : '%'}',
                            TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 9,
                              color: activeColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Legend row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 16, height: 2, color: activeColor),
              const SizedBox(width: 6),
              Text(
                metrics[_activeMetric]['label'] as String,
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 8,
                  color: activeColor,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSprintCard(Map<String, dynamic> sprint, int index) {
    final status = sprint['status'] as String? ?? 'unknown';
    final isCompleted = status == 'completed';
    final isActive = status == 'active';
    final statusColor = isCompleted
        ? AppTheme.primary
        : isActive
        ? AppTheme.amber
        : AppTheme.textMuted;
    final shipped = sprint['shipped'] as bool? ?? false;

    String dateStr = '';
    try {
      final dt = DateTime.parse(sprint['startedAt'] as String? ?? '');
      dateStr = DateFormat('MMM dd, yyyy').format(dt);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: isActive ? AppTheme.amber : AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.gridLine, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sprint['projectName'] as String? ?? 'Unknown Project',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 8,
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sprint['objective'] as String? ?? '',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      dateStr,
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${sprint['stagesCompleted']}/${sprint['stagesTotal']} stages',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (shipped)
                      const Text(
                        '✓ SHIPPED',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if ((sprint['lastLesson'] as String? ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(height: 1, color: AppTheme.gridLine),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '// ',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 10,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          sprint['lastLesson'] as String,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            color: AppTheme.textMuted,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
