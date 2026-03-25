import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_navigation.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_skeleton_widget.dart';
import '../../services/background_sync_service.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/perplexity_research_service.dart';
import '../../core/di/injection.dart';
import './widgets/vault_coverage_panel_widget.dart';
import './widgets/vault_entry_card_widget.dart';
import './widgets/vault_filter_bar_widget.dart';
import './widgets/vault_quick_add_widget.dart';

class VaultScreen extends ConsumerStatefulWidget {
  const VaultScreen({super.key});

  @override
  ConsumerState<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends ConsumerState<VaultScreen>
    with SingleTickerProviderStateMixin {
  String _selectedFilter = 'all';
  bool _showCoverage = true;
  late AnimationController _entranceController;
  bool _glitchTrigger = false;
  SyncStatus _syncStatus = SyncStatus.idle;
  bool _isLoading = true;
  bool _showResearchPanel = false;
  bool _isLoadingResearch = false;
  List<String> _researchAngles = [];
  String _researchError = '';
  StreamSubscription<SyncStatus>? _syncStatusSub;

  final List<Map<String, dynamic>> _defaultEntryMaps = [
    {
      'id': 'e001',
      'type': 'how_it_works',
      'content':
          'TCP uses a three-way handshake: SYN → SYN-ACK → ACK. Server must call listen() before accept() to queue incoming connections.',
      'inputMethod': 'text',
      'researchValue': 'high',
      'timestamp': '10:42 AM',
      'date': 'Today',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    },
    {
      'id': 'e002',
      'type': 'gotcha',
      'content':
          'recv() does not guarantee full message — partial reads are normal. Must loop until CRLF or connection close. Most beginners miss this.',
      'inputMethod': 'voice',
      'researchValue': 'high',
      'timestamp': '9:15 AM',
      'date': 'Today',
      'resolvesQuestion': false,
      'introducesGap': true,
      'sourceUrl': null,
    },
    {
      'id': 'e003',
      'type': 'implementation_approach',
      'content':
          'Start with single-threaded blocking I/O. Get the echo working first. Concurrency is out of scope for this sprint.',
      'inputMethod': 'text',
      'researchValue': 'medium',
      'timestamp': '8:30 AM',
      'date': 'Today',
      'resolvesQuestion': true,
      'introducesGap': false,
      'sourceUrl': null,
    },
    {
      'id': 'e004',
      'type': 'reference',
      'content':
          'Beej\'s Guide to Network Programming — Chapter 5 covers socket setup completely.',
      'inputMethod': 'url_clip',
      'researchValue': 'high',
      'timestamp': '7:55 PM',
      'date': 'Yesterday',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': 'https://beej.us/guide/bgnet/',
    },
    {
      'id': 'e005',
      'type': 'question',
      'content':
          'What happens to queued connections when server is processing one client? Does listen() backlog parameter matter here?',
      'inputMethod': 'text',
      'researchValue': 'medium',
      'timestamp': '6:10 PM',
      'date': 'Yesterday',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    },
    {
      'id': 'e006',
      'type': 'concept',
      'content':
          'Socket is a file descriptor in Unix. Everything is a file — read/write work on sockets too. This makes the API consistent with file I/O.',
      'inputMethod': 'handwriting',
      'researchValue': 'medium',
      'timestamp': '3:22 PM',
      'date': 'Tuesday',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    },
    {
      'id': 'e007',
      'type': 'constraint',
      'content':
          'Must work with netcat: nc localhost 8080. No custom client. Standard tool validation only.',
      'inputMethod': 'text',
      'researchValue': 'high',
      'timestamp': '11:00 AM',
      'date': 'Tuesday',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    },
    {
      'id': 'e008',
      'type': 'prior_art',
      'content':
          'Redis uses a single-threaded event loop with select(). Not using that pattern — blocking I/O is simpler for Tier 2.',
      'inputMethod': 'text',
      'researchValue': 'low',
      'timestamp': '2:45 PM',
      'date': 'Monday',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    },
  ];

  late List<_EntryModel> _allEntries;
  List<_EntryModel> get _filteredEntries {
    if (_selectedFilter == 'all') return _allEntries;
    return _allEntries.where((e) => e.type == _selectedFilter).toList();
  }

  @override
  void initState() {
    super.initState();
    _allEntries = _defaultEntryMaps.map(_EntryModel.fromMap).toList();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _loadStoredEntries();
    _initSync();
  }

  Future<void> _loadStoredEntries() async {
    setState(() => _isLoading = true);
    final stored = await ref
        .read(localStorageServiceProvider)
        .loadVaultEntries();
    if (stored.isNotEmpty) {
      setState(() {
        _allEntries = stored.map(_EntryModel.fromMap).toList();
        _glitchTrigger = !_glitchTrigger;
        _isLoading = false;
      });
    } else {
      // Seed local storage with defaults on first run
      await ref
          .read(localStorageServiceProvider)
          .saveVaultEntries(_defaultEntryMaps);
      setState(() => _isLoading = false);
    }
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

  @override
  void dispose() {
    _syncStatusSub?.cancel();
    _entranceController.dispose();
    super.dispose();
  }

  Map<String, List<_EntryModel>> get _groupedEntries {
    final Map<String, List<_EntryModel>> grouped = {};
    for (final entry in _filteredEntries) {
      grouped.putIfAbsent(entry.date, () => []).add(entry);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.background,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: ScanlineOverlay(
          opacity: 0.035,
          lineSpacing: 3,
          child: GlitchTransition(
            trigger: _glitchTrigger,
            duration: const Duration(milliseconds: 300),
            child: isTablet
                ? _buildTabletLayout(bottomPadding)
                : _buildPhoneLayout(bottomPadding),
          ),
        ),
      ),
      bottomNavigationBar: AppNavigationWidget(
        currentIndex: 1,
        onDestinationSelected: (index) {
          final routes = [
            AppRoutes.homeScreen,
            AppRoutes.vaultScreen,
            AppRoutes.fridayReviewScreen,
            AppRoutes.sprintDashboardScreen,
            AppRoutes.reflectionScreen,
          ];
          if (index != 1) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              routes[index],
              (route) => false,
            );
          }
        },
      ),
    );
  }

  Widget _buildPhoneLayout(double bottomPadding) {
    final grouped = _groupedEntries;
    final dateGroups = grouped.keys.toList();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildAppBar()),
        SliverToBoxAdapter(
          child: VaultQuickAddWidget(
            onAdd: _syncStatus == SyncStatus.offline
                ? (content, type) => _addEntryOffline(content, type)
                : (content, type) => _addEntry(content, type),
          ),
        ),
        SliverToBoxAdapter(child: _buildResearchPanel()),
        if (_showCoverage)
          SliverToBoxAdapter(
            child: VaultCoveragePanelWidget(
              onDismiss: () => setState(() => _showCoverage = false),
            ),
          ),
        SliverToBoxAdapter(
          child: VaultFilterBarWidget(
            selectedFilter: _selectedFilter,
            onFilterChanged: (f) => setState(() => _selectedFilter = f),
            counts: _getFilterCounts(),
          ),
        ),
        SliverToBoxAdapter(child: _buildSyncStatusBar()),
        if (_isLoading)
          SliverToBoxAdapter(
            child: TerminalShimmerList(
              label: 'LOADING_VAULT_ENTRIES',
              count: 4,
            ),
          )
        else if (_filteredEntries.isEmpty)
          SliverFillRemaining(
            child: TerminalEmptyState(
              systemLabel: 'VAULT_INVENTORY // NO_ENTRIES_FOUND',
              message:
                  'No research entries match the current filter.\nCapture your first entry above — text, voice, URL, or photo.',
              asciiLines: const [
                '  ┌─────────────────────────────┐',
                '  │  VAULT_DB: EMPTY            │',
                '  │  ENTRIES: 0                 │',
                '  │  STATUS: AWAITING_INPUT      │',
                '  └─────────────────────────────┘',
              ],
              ctaLabel: 'Add First Entry',
              onCta: () {},
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate((context, groupIndex) {
              final date = dateGroups[groupIndex];
              final entries = grouped[date]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(date),
                  ...entries.asMap().entries.map((e) {
                    return AnimatedBuilder(
                      animation: _entranceController,
                      builder: (context, child) {
                        final delay = (e.key * 0.06).clamp(0.0, 0.5);
                        final end = (delay + 0.35).clamp(0.0, 1.0);
                        final anim = CurvedAnimation(
                          parent: _entranceController,
                          curve: Interval(
                            delay,
                            end,
                            curve: Curves.easeOutCubic,
                          ),
                        );
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.1),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: VaultEntryCardWidget(entry: e.value),
                    );
                  }),
                ],
              );
            }, childCount: dateGroups.length),
          ),
        SliverToBoxAdapter(child: SizedBox(height: bottomPadding + 80)),
      ],
    );
  }

  Widget _buildTabletLayout(double bottomPadding) {
    return Row(
      children: [
        SizedBox(
          width: 360,
          child: Column(
            children: [
              _buildAppBar(),
              VaultQuickAddWidget(
                onAdd: _syncStatus == SyncStatus.offline
                    ? (content, type) => _addEntryOffline(content, type)
                    : (content, type) => _addEntry(content, type),
              ),
              if (_showCoverage)
                VaultCoveragePanelWidget(
                  onDismiss: () => setState(() => _showCoverage = false),
                ),
              _buildSyncStatusBar(),
              const Spacer(),
            ],
          ),
        ),
        Container(width: 1, color: AppTheme.glassBorder),
        Expanded(
          child: Column(
            children: [
              VaultFilterBarWidget(
                selectedFilter: _selectedFilter,
                onFilterChanged: (f) => setState(() => _selectedFilter = f),
                counts: _getFilterCounts(),
              ),
              Expanded(
                child: _isLoading
                    ? TerminalShimmerList(
                        label: 'LOADING_VAULT_ENTRIES',
                        count: 4,
                      )
                    : _filteredEntries.isEmpty
                    ? TerminalEmptyState(
                        systemLabel: 'VAULT_INVENTORY // NO_ENTRIES_FOUND',
                        message:
                            'No research entries match the current filter.',
                        asciiLines: const [
                          '  VAULT_DB: EMPTY',
                          '  ENTRIES: 0',
                          '  STATUS: AWAITING_INPUT',
                        ],
                        ctaLabel: 'Add First Entry',
                        onCta: () {},
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(bottom: bottomPadding + 80),
                        itemCount: _filteredEntries.length,
                        itemBuilder: (context, index) => VaultEntryCardWidget(
                          entry: _filteredEntries[index],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSyncStatusBar() {
    final isOnline = _syncStatus.isOnline || _syncStatus == SyncStatus.idle;
    final color = isOnline ? AppTheme.primary : AppTheme.amber;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(8),
        border: Border.all(color: color.withAlpha(50)),
      ),
      child: Row(
        children: [
          Container(width: 5, height: 5, color: color),
          const SizedBox(width: 8),
          Text(
            '// VAULT_SYNC: ${_syncStatus == SyncStatus.idle ? "LOCAL" : _syncStatus.label}',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.8,
            ),
          ),
          const Spacer(),
          Text(
            'ENTRIES: ${_allEntries.length}',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '> VAULT_INVENTORY',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _queryResearchAngles,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    border: Border.all(color: AppTheme.primary),
                  ),
                  child: const Text(
                    '> RESEARCH_GAPS',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.amber.withAlpha(100)),
                ),
                child: Text(
                  'ENTRIES: ${_allEntries.length}/50',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.amber,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'TCP_ECHO_SERVER // DAY_3/5',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResearchPanel() {
    if (!_showResearchPanel) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.primary.withAlpha(120)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                Container(width: 6, height: 6, color: AppTheme.primary),
                const SizedBox(width: 8),
                const Text(
                  'PERPLEXITY // RESEARCH_GAP_ANALYSIS',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => setState(() => _showResearchPanel = false),
                  child: const Text(
                    '[X]',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 9,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _isLoadingResearch
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '> QUERYING_RESEARCH_GAPS...',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TerminalShimmerList(label: 'ANALYZING', count: 3),
                    ],
                  )
                : _researchError.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '! $_researchError',
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: AppTheme.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _queryResearchAngles,
                        child: const Text(
                          '> RETRY',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '// MISSING_RESEARCH_ANGLES:',
                        style: TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 9,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._researchAngles.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${e.key + 1}. ',
                                style: const TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 9,
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  e.value,
                                  style: const TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 9,
                                    color: AppTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_researchAngles.isEmpty)
                        const Text(
                          '// No gaps detected — research looks comprehensive.',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 9,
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

  Widget _buildDateHeader(String date) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Row(
        children: [
          Text(
            '// ${date.toUpperCase()}',
            style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: AppTheme.gridLine)),
        ],
      ),
    );
  }

  Map<String, int> _getFilterCounts() {
    final counts = <String, int>{'all': _allEntries.length};
    for (final entry in _allEntries) {
      counts[entry.type] = (counts[entry.type] ?? 0) + 1;
    }
    return counts;
  }

  void _addEntry(String content, String type) async {
    HapticFeedback.lightImpact();
    if (content.trim().isEmpty) return;
    final newEntry = {
      'id': 'e_new_${DateTime.now().millisecondsSinceEpoch}',
      'type': type,
      'content': content,
      'inputMethod': 'text',
      'researchValue': 'medium',
      'timestamp': 'Just now',
      'date': 'Today',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    };
    setState(() {
      _allEntries.insert(0, _EntryModel.fromMap(newEntry));
      _glitchTrigger = !_glitchTrigger;
    });
    // Persist locally and enqueue for sync
    await ref.read(localStorageServiceProvider).addVaultEntry(newEntry);
  }

  /// Offline-safe add: queues the change for later sync
  void _addEntryOffline(String content, String type) async {
    HapticFeedback.lightImpact();
    if (content.trim().isEmpty) return;
    final newEntry = {
      'id': 'e_new_${DateTime.now().millisecondsSinceEpoch}',
      'type': type,
      'content': content,
      'inputMethod': 'text',
      'researchValue': 'medium',
      'timestamp': 'Just now',
      'date': 'Today',
      'resolvesQuestion': false,
      'introducesGap': false,
      'sourceUrl': null,
    };
    setState(() {
      _allEntries.insert(0, _EntryModel.fromMap(newEntry));
      _glitchTrigger = !_glitchTrigger;
    });
    await ref.read(localStorageServiceProvider).addVaultEntry(newEntry);
    // Queue for background sync when connection returns
    await ref
        .read(backgroundSyncServiceProvider)
        .queueChange('vault_entry_add', newEntry);
  }

  Future<void> _queryResearchAngles() async {
    if (_allEntries.isEmpty) return;
    setState(() {
      _showResearchPanel = true;
      _isLoadingResearch = true;
      _researchAngles = [];
      _researchError = '';
    });
    HapticFeedback.lightImpact();

    try {
      // Extract topic from first entry or use a generic topic
      final topic = _allEntries.isNotEmpty
          ? _allEntries.first.content.split(' ').take(6).join(' ')
          : 'current sprint topic';
      final existingContent = _allEntries
          .take(8)
          .map((e) => e.content)
          .toList();

      final angles = await PerplexityResearchService.instance.getMissingAngles(
        topic: topic,
        existingEntries: existingContent,
      );
      if (mounted) {
        setState(() {
          _researchAngles = angles;
          _isLoadingResearch = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _researchError = 'Research query failed. Check connection.';
          _isLoadingResearch = false;
        });
      }
    }
  }
}

class _EntryModel {
  final String id;
  final String type;
  final String content;
  final String inputMethod;
  final String researchValue;
  final String timestamp;
  final String date;
  final bool resolvesQuestion;
  final bool introducesGap;
  final String? sourceUrl;

  const _EntryModel({
    required this.id,
    required this.type,
    required this.content,
    required this.inputMethod,
    required this.researchValue,
    required this.timestamp,
    required this.date,
    required this.resolvesQuestion,
    required this.introducesGap,
    this.sourceUrl,
  });

  factory _EntryModel.fromMap(Map<String, dynamic> map) {
    return _EntryModel(
      id: map['id'] as String,
      type: map['type'] as String,
      content: map['content'] as String,
      inputMethod: map['inputMethod'] as String,
      researchValue: map['researchValue'] as String,
      timestamp: map['timestamp'] as String,
      date: map['date'] as String,
      resolvesQuestion: map['resolvesQuestion'] as bool,
      introducesGap: map['introducesGap'] as bool,
      sourceUrl: map['sourceUrl'] as String?,
    );
  }
}
