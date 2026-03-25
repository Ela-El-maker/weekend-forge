import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../services/log_service.dart';
import '../../core/di/injection.dart';
import '../providers/sprint_notifier.dart';
import '../../services/background_sync_service.dart';
import '../../services/terminal_effects_service.dart';

class DecisionLogScreen extends ConsumerStatefulWidget {
  const DecisionLogScreen({super.key});

  @override
  ConsumerState<DecisionLogScreen> createState() => _DecisionLogScreenState();
}

class _DecisionLogScreenState extends ConsumerState<DecisionLogScreen>
    with SingleTickerProviderStateMixin {
  List<DecisionEntry> _entries = [];
  bool _isLoading = true;
  bool _showAddForm = false;
  late AnimationController _animController;
  SyncStatus _syncStatus = SyncStatus.idle;
  StreamSubscription<SyncStatus>? _syncStatusSub;

  // Form
  DecisionEntryType _selectedType = DecisionEntryType.decision;
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  final _tradeoffCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadEntries();
    _initSync();
  }

  @override
  void dispose() {
    _syncStatusSub?.cancel();
    _animController.dispose();
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _reasonCtrl.dispose();
    _tradeoffCtrl.dispose();
    super.dispose();
  }

  Future<void> _initSync() async {
    await ref.read(backgroundSyncServiceProvider).init();
    _syncStatusSub?.cancel();
    _syncStatusSub = ref.read(backgroundSyncServiceProvider).syncStatus.listen((
      status,
    ) {
      if (mounted) setState(() => _syncStatus = status);
    });
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final sprintId = ref.read(sprintNotifierProvider).activeSprint?.id;
    final entries = await DecisionLogService.instance.loadEntries(
      sprintId: sprintId,
    );
    // Also try to load from API
    if (sprintId != null) {
      final repo = ref.read(decisionRepositoryProvider);
      final result = await repo.getDecisions(sprintId);
      if (result.isSuccess && result.data.isNotEmpty) {
        final apiEntries = result.data
            .map(
              (e) => DecisionEntry.fromMap(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
        setState(() {
          _entries = apiEntries;
          _isLoading = false;
        });
        return;
      }
    }
    setState(() {
      _entries = entries;
      _isLoading = false;
    });
    _animController.forward();
  }

  Future<void> _addEntry() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty || content.isEmpty) return;

    HapticFeedback.mediumImpact();
    final sprintId =
        ref.read(sprintNotifierProvider).activeSprint?.id ?? 'local';

    final entry = await DecisionLogService.instance.addEntry(
      sprintId: sprintId,
      type: _selectedType,
      title: title,
      content: content,
      reason: _reasonCtrl.text.trim(),
      tradeoff: _tradeoffCtrl.text.trim(),
    );

    if (_syncStatus == SyncStatus.offline) {
      // Queue for background sync when connection returns
      await ref
          .read(backgroundSyncServiceProvider)
          .queueChange('decision_add', entry.toMap());
    } else {
      // Also sync to API if we have an active sprint
      if (sprintId != 'local') {
        await ref
            .read(decisionRepositoryProvider)
            .addDecision(sprintId, entry.toMap());
      }
    }

    _titleCtrl.clear();
    _contentCtrl.clear();
    _reasonCtrl.clear();
    _tradeoffCtrl.clear();

    setState(() {
      _entries.insert(0, entry);
      _showAddForm = false;
    });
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
                  if (_showAddForm) _buildAddForm(),
                  Expanded(child: _buildEntryList()),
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
            '[DECISION_LOG]',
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
            onTap: () => setState(() => _showAddForm = !_showAddForm),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _showAddForm
                    ? AppTheme.primaryContainer
                    : Colors.transparent,
                border: Border.all(
                  color: _showAddForm ? AppTheme.primary : AppTheme.border,
                ),
              ),
              child: Text(
                _showAddForm ? '[CANCEL]' : '[+ ADD]',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: _showAddForm ? AppTheme.primary : AppTheme.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// NEW_DECISION_ENTRY',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          // Type selector
          Row(
            children: DecisionEntryType.values
                .map(
                  (t) => Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = t),
                      child: Container(
                        margin: EdgeInsets.only(
                          right: t != DecisionEntryType.values.last ? 6 : 0,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: _selectedType == t
                              ? AppTheme.primaryContainer
                              : Colors.transparent,
                          border: Border.all(
                            color: _selectedType == t
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            t.label.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: _selectedType == t
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          _buildFormField(_titleCtrl, 'TITLE', 'Short description'),
          const SizedBox(height: 8),
          _buildFormField(
            _contentCtrl,
            'CONTENT',
            'Full reasoning',
            maxLines: 3,
          ),
          const SizedBox(height: 8),
          _buildFormField(
            _reasonCtrl,
            'REASON (optional)',
            'Why this decision',
          ),
          const SizedBox(height: 8),
          _buildFormField(
            _tradeoffCtrl,
            'TRADEOFF (optional)',
            'What this costs',
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _addEntry,
            child: Container(
              width: double.infinity,
              height: 40,
              color: AppTheme.primary,
              child: const Center(
                child: Text(
                  '> COMMIT_ENTRY',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 12,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 9,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.background,
            border: Border.all(color: AppTheme.border),
          ),
          child: TextField(
            controller: ctrl,
            maxLines: maxLines,
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 12,
              color: AppTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntryList() {
    if (_isLoading) {
      return TerminalShimmerList(label: 'LOADING_DECISION_LOG', count: 3);
    }
    if (_entries.isEmpty) {
      return TerminalEmptyState(
        systemLabel: 'DECISION_LOG // NO_ENTRIES_FOUND',
        message:
            'No decisions logged yet.\nUse [+ ADD] to record tradeoffs, technical choices, and abandoned approaches.',
        asciiLines: const [
          '  ┌──────────────────────────────┐',
          '  │  DECISION_LOG: EMPTY         │',
          '  │  ENTRIES: 0                  │',
          '  │  STATUS: AWAITING_INPUT      │',
          '  └──────────────────────────────┘',
        ],
        ctaLabel: 'Log First Decision',
        onCta: () => setState(() => _showAddForm = true),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _entries.length,
      itemBuilder: (context, i) => _buildEntryCard(_entries[i]),
    );
  }

  Widget _buildEntryCard(DecisionEntry entry) {
    final typeColor = entry.type == DecisionEntryType.abandoned
        ? AppTheme.error
        : entry.type == DecisionEntryType.technicalChoice
        ? AppTheme.amber
        : AppTheme.primary;

    String timeStr = '';
    try {
      timeStr = DateFormat('HH:mm').format(entry.timestamp);
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          left: BorderSide(color: typeColor, width: 3),
          right: const BorderSide(color: AppTheme.border, width: 1),
          top: const BorderSide(color: AppTheme.border, width: 1),
          bottom: const BorderSide(color: AppTheme.border, width: 1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withAlpha(30),
                    border: Border.all(color: typeColor),
                  ),
                  child: Text(
                    entry.type.label.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 8,
                      color: typeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              entry.title,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.content,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            if (entry.reason.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '// reason: ${entry.reason}',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
            if (entry.tradeoff.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                '// tradeoff: ${entry.tradeoff}',
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
