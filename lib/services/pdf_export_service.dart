import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// Service for generating terminal-styled PDFs and sharing them
class PdfExportService {
  static PdfExportService? _instance;

  PdfExportService._();

  static PdfExportService get instance {
    _instance ??= PdfExportService._();
    return _instance!;
  }

  static const PdfColor _termGreen = PdfColor.fromInt(0xFF00FF41);
  // _termBackground removed — not used in current PDF layout
  static const PdfColor _termSurface = PdfColor.fromInt(0xFF111111);
  static const PdfColor _termBorder = PdfColor.fromInt(0xFF1A1A1A);
  static const PdfColor _termAmber = PdfColor.fromInt(0xFFFFB800);
  static const PdfColor _termMuted = PdfColor.fromInt(0xFF555555);
  static const PdfColor _termSecondary = PdfColor.fromInt(0xFF888888);
  static const PdfColor _termError = PdfColor.fromInt(0xFFFF3B3B);
  static const PdfColor _termWhite = PdfColor.fromInt(0xFFE0E0E0);

  /// Generate and share a terminal-styled PDF for a reflection sprint
  Future<void> exportReflectionPdf({
    required Map<String, dynamic> sprintData,
    required Map<String, dynamic> aiInsights,
    required List<Map<String, dynamic>> stageTimes,
    required int userRating,
    required String commitment,
  }) async {
    final bytes = await _buildReflectionPdf(
      sprintData: sprintData,
      aiInsights: aiInsights,
      stageTimes: stageTimes,
      userRating: userRating,
      commitment: commitment,
    );
    await _sharePdf(
      bytes,
      'sprint_reflection_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Generate and share a terminal-styled PDF for sprint history
  Future<void> exportHistoryPdf({
    required List<Map<String, dynamic>> sprints,
  }) async {
    final bytes = await _buildHistoryPdf(sprints: sprints);
    await _sharePdf(
      bytes,
      'sprint_history_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  Future<void> _sharePdf(Uint8List bytes, String filename) async {
    if (kIsWeb) {
      // Web: trigger browser download via share_plus
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: filename, mimeType: 'application/pdf'),
          ],
          subject: 'WeekendForge Sprint Report',
        ),
      );
    } else {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes, name: filename, mimeType: 'application/pdf'),
          ],
          subject: 'WeekendForge Sprint Report',
        ),
      );
    }
  }

  Future<Uint8List> _buildReflectionPdf({
    required Map<String, dynamic> sprintData,
    required Map<String, dynamic> aiInsights,
    required List<Map<String, dynamic>> stageTimes,
    required int userRating,
    required String commitment,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
        ),
        build: (context) => [
          _buildTerminalHeader('SPRINT_REFLECTION_REPORT'),
          pw.SizedBox(height: 16),
          _buildMetaBlock(sprintData, userRating),
          pw.SizedBox(height: 16),
          _buildSectionHeader('// STAGE_TIME_BREAKDOWN'),
          pw.SizedBox(height: 8),
          _buildStageTable(stageTimes),
          pw.SizedBox(height: 16),
          _buildSectionHeader('// AI_INSIGHTS'),
          pw.SizedBox(height: 8),
          _buildInsightBlock(
            'WHAT_SHIPPED',
            aiInsights['whatShipped'] as String? ?? '',
          ),
          pw.SizedBox(height: 8),
          _buildInsightBlock(
            'WHAT_DIDNT',
            aiInsights['whatDidnt'] as String? ?? '',
          ),
          pw.SizedBox(height: 8),
          _buildInsightBlock(
            'TIME_ANALYSIS',
            aiInsights['timeAnalysis'] as String? ?? '',
          ),
          pw.SizedBox(height: 8),
          _buildInsightBlock(
            'PATTERN_DETECTED',
            aiInsights['patternDetected'] as String? ?? '',
          ),
          pw.SizedBox(height: 8),
          _buildInsightBlock(
            'NEXT_SPRINT_SUGGESTION',
            aiInsights['nextSprintSuggestion'] as String? ?? '',
          ),
          pw.SizedBox(height: 16),
          if (commitment.isNotEmpty) ...[
            _buildSectionHeader('// COMMITMENT'),
            pw.SizedBox(height: 8),
            _buildCommitmentBlock(commitment),
            pw.SizedBox(height: 16),
          ],
          _buildTerminalFooter(),
        ],
      ),
    );

    return doc.save();
  }

  Future<Uint8List> _buildHistoryPdf({
    required List<Map<String, dynamic>> sprints,
  }) async {
    final doc = pw.Document();

    final completed = sprints.where((s) => s['status'] == 'completed').length;
    final shipped = sprints.where((s) => s['shipped'] == true).length;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: pw.Font.helvetica(),
          bold: pw.Font.helveticaBold(),
        ),
        build: (context) => [
          _buildTerminalHeader('SPRINT_HISTORY_REPORT'),
          pw.SizedBox(height: 16),
          _buildHistoryStats(sprints.length, completed, shipped),
          pw.SizedBox(height: 16),
          _buildSectionHeader('// SPRINT_LOG'),
          pw.SizedBox(height: 8),
          ...sprints.map((s) => _buildSprintHistoryCard(s)),
          pw.SizedBox(height: 16),
          _buildTerminalFooter(),
        ],
      ),
    );

    return doc.save();
  }

  // ─── PDF Building Blocks ──────────────────────────────────────────────────────

  pw.Widget _buildTerminalHeader(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border.all(color: _termGreen, width: 1.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Container(width: 8, height: 8, color: _termGreen),
              pw.SizedBox(width: 8),
              pw.Text(
                '> WEEKENDFORGE_TERMINAL v1.0',
                style: pw.TextStyle(
                  font: pw.Font.helveticaBold(),
                  fontSize: 9,
                  color: _termMuted,
                  letterSpacing: 1.5,
                ),
              ),
              pw.Spacer(),
              pw.Text(
                DateTime.now().toIso8601String().substring(0, 10),
                style: pw.TextStyle(fontSize: 8, color: _termMuted),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            '[$title]',
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 16,
              color: _termGreen,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSectionHeader(String label) {
    return pw.Row(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            font: pw.Font.helveticaBold(),
            fontSize: 9,
            color: _termMuted,
            letterSpacing: 1,
          ),
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(child: pw.Container(height: 0.5, color: _termBorder)),
      ],
    );
  }

  pw.Widget _buildMetaBlock(Map<String, dynamic> sprintData, int rating) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border.all(color: _termBorder),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _buildMetaRow('PROJECT', sprintData['projectName'] as String? ?? ''),
          pw.SizedBox(height: 4),
          _buildMetaRow('SPRINT', '#${sprintData['sprintNumber'] ?? 1}'),
          pw.SizedBox(height: 4),
          _buildMetaRow('DATE', sprintData['date'] as String? ?? ''),
          pw.SizedBox(height: 4),
          _buildMetaRow(
            'FOCUS_TIME',
            '${sprintData['totalFocusMinutes'] ?? 0} min',
          ),
          pw.SizedBox(height: 4),
          _buildMetaRow(
            'STAGES',
            '${sprintData['completedStages'] ?? 0}/${sprintData['plannedStages'] ?? 0} completed',
          ),
          pw.SizedBox(height: 4),
          _buildMetaRow(
            'MVP_SHIPPED',
            sprintData['mvpShipped'] == true ? 'YES' : 'NO',
          ),
          pw.SizedBox(height: 4),
          _buildMetaRow(
            'RATING',
            '${'★' * rating}${'☆' * (5 - rating)} ($rating/5)',
          ),
        ],
      ),
    );
  }

  pw.Widget _buildMetaRow(String label, String value) {
    return pw.Row(
      children: [
        pw.SizedBox(
          width: 120,
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 8,
              color: _termMuted,
              letterSpacing: 0.5,
            ),
          ),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: pw.Font.helveticaBold(),
            fontSize: 9,
            color: _termWhite,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildStageTable(List<Map<String, dynamic>> stages) {
    return pw.Container(
      decoration: pw.BoxDecoration(border: pw.Border.all(color: _termBorder)),
      child: pw.Column(
        children: [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: _termSurface,
            child: pw.Row(
              children: [
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    'STAGE',
                    style: pw.TextStyle(
                      font: pw.Font.helveticaBold(),
                      fontSize: 8,
                      color: _termMuted,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                pw.SizedBox(
                  width: 60,
                  child: pw.Text(
                    'PLANNED',
                    style: pw.TextStyle(fontSize: 8, color: _termMuted),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
                pw.SizedBox(
                  width: 60,
                  child: pw.Text(
                    'ACTUAL',
                    style: pw.TextStyle(fontSize: 8, color: _termMuted),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
                pw.SizedBox(
                  width: 70,
                  child: pw.Text(
                    'STATUS',
                    style: pw.TextStyle(fontSize: 8, color: _termMuted),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          ...stages.asMap().entries.map((entry) {
            final stage = entry.value;
            final planned = stage['planned'] as int? ?? 0;
            final actual = stage['actual'] as int? ?? 0;
            final diff = actual - planned;
            final diffColor = diff > 0 ? _termError : _termGreen;
            final status = stage['status'] as String? ?? '';
            final statusColor = status == 'completed'
                ? _termGreen
                : status == 'simplified'
                ? _termAmber
                : _termMuted;

            return pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  top: pw.BorderSide(color: _termBorder, width: 0.5),
                ),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Text(
                      stage['name'] as String? ?? '',
                      style: pw.TextStyle(
                        font: pw.Font.helveticaBold(),
                        fontSize: 9,
                        color: _termWhite,
                      ),
                    ),
                  ),
                  pw.SizedBox(
                    width: 60,
                    child: pw.Text(
                      '${planned}m',
                      style: pw.TextStyle(fontSize: 9, color: _termSecondary),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.SizedBox(
                    width: 60,
                    child: pw.Text(
                      '${actual}m ${diff != 0 ? '(${diff > 0 ? '+' : ''}$diff)' : ''}',
                      style: pw.TextStyle(
                        font: pw.Font.helveticaBold(),
                        fontSize: 9,
                        color: diff == 0 ? _termWhite : diffColor,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                  pw.SizedBox(
                    width: 70,
                    child: pw.Text(
                      status.toUpperCase(),
                      style: pw.TextStyle(
                        font: pw.Font.helveticaBold(),
                        fontSize: 8,
                        color: statusColor,
                      ),
                      textAlign: pw.TextAlign.right,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  pw.Widget _buildInsightBlock(String label, String content) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border(left: pw.BorderSide(color: _termGreen, width: 2)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 8,
              color: _termGreen,
              letterSpacing: 1,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            content,
            style: pw.TextStyle(
              fontSize: 9,
              color: _termSecondary,
              lineSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildCommitmentBlock(String commitment) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border.all(color: _termAmber, width: 1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '> NEXT_SPRINT_COMMITMENT',
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 8,
              color: _termAmber,
              letterSpacing: 1,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            commitment,
            style: pw.TextStyle(
              fontSize: 10,
              color: _termWhite,
              lineSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildHistoryStats(int total, int completed, int shipped) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border.all(color: _termBorder),
      ),
      child: pw.Row(
        children: [
          _buildStatCell('TOTAL', '$total'),
          pw.Container(width: 1, height: 40, color: _termBorder),
          _buildStatCell('COMPLETED', '$completed'),
          pw.Container(width: 1, height: 40, color: _termBorder),
          _buildStatCell('SHIPPED', '$shipped'),
          pw.Container(width: 1, height: 40, color: _termBorder),
          _buildStatCell(
            'SHIP_RATE',
            completed > 0 ? '${((shipped / completed) * 100).round()}%' : '0%',
          ),
        ],
      ),
    );
  }

  pw.Widget _buildStatCell(String label, String value) {
    return pw.Expanded(
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 18,
              color: _termGreen,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 7,
              color: _termMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSprintHistoryCard(Map<String, dynamic> sprint) {
    final status = sprint['status'] as String? ?? '';
    final shipped = sprint['shipped'] as bool? ?? false;
    final statusColor = status == 'completed' ? _termGreen : _termAmber;

    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _termSurface,
        border: pw.Border.all(color: _termBorder),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  sprint['projectName'] as String? ?? '',
                  style: pw.TextStyle(
                    font: pw.Font.helveticaBold(),
                    fontSize: 10,
                    color: _termWhite,
                  ),
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: statusColor),
                ),
                child: pw.Text(
                  status.toUpperCase(),
                  style: pw.TextStyle(
                    font: pw.Font.helveticaBold(),
                    fontSize: 7,
                    color: statusColor,
                  ),
                ),
              ),
              if (shipped) ...[
                pw.SizedBox(width: 6),
                pw.Text(
                  '✓ SHIPPED',
                  style: pw.TextStyle(
                    font: pw.Font.helveticaBold(),
                    fontSize: 8,
                    color: _termGreen,
                  ),
                ),
              ],
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            sprint['objective'] as String? ?? '',
            style: pw.TextStyle(fontSize: 8, color: _termSecondary),
          ),
          pw.SizedBox(height: 4),
          pw.Row(
            children: [
              pw.Text(
                '${sprint['stagesCompleted']}/${sprint['stagesTotal']} stages',
                style: pw.TextStyle(fontSize: 8, color: _termMuted),
              ),
              pw.SizedBox(width: 16),
              pw.Text(
                '${sprint['actualMinutes'] ?? 0} min',
                style: pw.TextStyle(fontSize: 8, color: _termMuted),
              ),
              if ((sprint['reflectionRating'] as int? ?? 0) > 0) ...[
                pw.SizedBox(width: 16),
                pw.Text(
                  'Rating: ${sprint['reflectionRating']}/5',
                  style: pw.TextStyle(fontSize: 8, color: _termMuted),
                ),
              ],
            ],
          ),
          if ((sprint['lastLesson'] as String? ?? '').isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              '// ${sprint['lastLesson']}',
              style: pw.TextStyle(
                fontSize: 8,
                color: _termMuted,
                fontStyle: pw.FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _buildTerminalFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _termBorder)),
      ),
      child: pw.Row(
        children: [
          pw.Text(
            'GENERATED_BY: WEEKENDFORGE_TERMINAL',
            style: pw.TextStyle(
              fontSize: 7,
              color: _termMuted,
              letterSpacing: 1,
            ),
          ),
          pw.Spacer(),
          pw.Text(
            'EOF',
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 7,
              color: _termGreen,
            ),
          ),
        ],
      ),
    );
  }
}
