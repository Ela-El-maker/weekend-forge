import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

/// Command palette — opened via two-finger tap anywhere in the app
class CommandPaletteWidget extends StatefulWidget {
  final VoidCallback? onClose;
  final Function(String command)? onCommand;

  const CommandPaletteWidget({super.key, this.onClose, this.onCommand});

  @override
  State<CommandPaletteWidget> createState() => _CommandPaletteWidgetState();
}

class _CommandPaletteWidgetState extends State<CommandPaletteWidget>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  String _query = '';

  final List<_CommandItem> _allCommands = [
    _CommandItem(
      icon: Icons.add_rounded,
      label: 'New Vault Entry',
      shortcut: 'vault.add',
      category: 'VAULT',
      color: AppTheme.primary,
    ),
    _CommandItem(
      icon: Icons.filter_list_rounded,
      label: 'Filter Vault Entries',
      shortcut: 'vault.filter',
      category: 'VAULT',
      color: AppTheme.primary,
    ),
    _CommandItem(
      icon: Icons.play_arrow_rounded,
      label: 'Start Sprint',
      shortcut: 'sprint.start',
      category: 'SPRINT',
      color: AppTheme.success,
    ),
    _CommandItem(
      icon: Icons.pause_rounded,
      label: 'Pause Timer',
      shortcut: 'sprint.pause',
      category: 'SPRINT',
      color: AppTheme.success,
    ),
    _CommandItem(
      icon: Icons.coffee_rounded,
      label: 'Start Break',
      shortcut: 'sprint.break',
      category: 'SPRINT',
      color: AppTheme.amber,
    ),
    _CommandItem(
      icon: Icons.check_circle_outline_rounded,
      label: 'Complete Stage',
      shortcut: 'sprint.stage_done',
      category: 'SPRINT',
      color: AppTheme.success,
    ),
    _CommandItem(
      icon: Icons.edit_note_rounded,
      label: 'Add Build Log Entry',
      shortcut: 'log.add',
      category: 'LOG',
      color: AppTheme.researchColor,
    ),
    _CommandItem(
      icon: Icons.push_pin_rounded,
      label: 'Pin Build Log Item',
      shortcut: 'log.pin',
      category: 'LOG',
      color: AppTheme.researchColor,
    ),
    _CommandItem(
      icon: Icons.auto_awesome_rounded,
      label: 'Run AI Synthesis',
      shortcut: 'ai.synthesize',
      category: 'AI',
      color: AppTheme.amber,
    ),
    _CommandItem(
      icon: Icons.psychology_rounded,
      label: 'Start Judgement Day',
      shortcut: 'ai.judge',
      category: 'AI',
      color: AppTheme.amber,
    ),
    _CommandItem(
      icon: Icons.history_rounded,
      label: 'View History',
      shortcut: 'nav.history',
      category: 'NAVIGATE',
      color: AppTheme.textSecondary,
    ),
    _CommandItem(
      icon: Icons.settings_rounded,
      label: 'Open Settings',
      shortcut: 'nav.settings',
      category: 'NAVIGATE',
      color: AppTheme.textSecondary,
    ),
    _CommandItem(
      icon: Icons.lock_rounded,
      label: 'Lock Sprint Scope',
      shortcut: 'sprint.lock',
      category: 'SPRINT',
      color: AppTheme.error,
    ),
  ];

  List<_CommandItem> get _filtered {
    if (_query.isEmpty) return _allCommands;
    final q = _query.toLowerCase();
    return _allCommands
        .where(
          (c) =>
              c.label.toLowerCase().contains(q) ||
              c.shortcut.toLowerCase().contains(q) ||
              c.category.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  void _close() {
    _animCtrl.reverse().then((_) => widget.onClose?.call());
  }

  void _executeCommand(_CommandItem cmd) {
    HapticFeedback.selectionClick();
    widget.onCommand?.call(cmd.shortcut);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 60, 16, 16),
            constraints: const BoxConstraints(maxHeight: 480),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.primary.withAlpha(80)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSearchBar(),
                const Divider(height: 1, color: AppTheme.border),
                Flexible(child: _buildCommandList()),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Text(
            '> ',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 14,
              color: AppTheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _focusNode,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 13,
                color: AppTheme.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Type a command...',
                hintStyle: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  color: AppTheme.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          GestureDetector(
            onTap: _close,
            child: const Text(
              '[ESC]',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textMuted,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommandList() {
    final items = _filtered;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          '// NO_COMMANDS_FOUND: "$_query"',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: AppTheme.textMuted,
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final cmd = items[index];
        return _CommandRow(item: cmd, onTap: () => _executeCommand(cmd));
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border)),
        color: AppTheme.surfaceVariant,
      ),
      child: Row(
        children: [
          const Text(
            'COMMAND_PALETTE',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              color: AppTheme.textMuted,
              letterSpacing: 1.0,
            ),
          ),
          const Spacer(),
          const Text(
            '2-FINGER TAP to open',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  final _CommandItem item;
  final VoidCallback onTap;

  const _CommandRow({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: item.color.withAlpha(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              color: item.color.withAlpha(20),
              child: Icon(item.icon, size: 14, color: item.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
                color: AppTheme.surfaceVariant,
              ),
              child: Text(
                '[${item.category}]',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 8,
                  color: item.color,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommandItem {
  final IconData icon;
  final String label;
  final String shortcut;
  final String category;
  final Color color;

  const _CommandItem({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.category,
    required this.color,
  });
}
