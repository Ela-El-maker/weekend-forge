import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

/// Swipeable vault entry card — swipe right to accept/pin, swipe left to dismiss
class VaultEntryCardWidget extends StatefulWidget {
  final dynamic entry;
  final VoidCallback? onAccept;
  final VoidCallback? onDismiss;

  const VaultEntryCardWidget({
    super.key,
    required this.entry,
    this.onAccept,
    this.onDismiss,
  });

  @override
  State<VaultEntryCardWidget> createState() => _VaultEntryCardWidgetState();
}

class _VaultEntryCardWidgetState extends State<VaultEntryCardWidget>
    with SingleTickerProviderStateMixin {
  bool _isAccepted = false;
  late AnimationController _acceptAnim;
  late Animation<double> _acceptScale;

  @override
  void initState() {
    super.initState();
    _acceptAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _acceptScale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _acceptAnim, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _acceptAnim.dispose();
    super.dispose();
  }

  Color get _typeColor {
    switch (widget.entry.type as String) {
      case 'concept':
        return AppTheme.primary;
      case 'how_it_works':
        return AppTheme.researchColor;
      case 'implementation_approach':
        return AppTheme.success;
      case 'gotcha':
        return AppTheme.amber;
      case 'question':
        return AppTheme.error;
      case 'constraint':
        return AppTheme.amber;
      case 'reference':
        return AppTheme.textSecondary;
      case 'prior_art':
        return AppTheme.textMuted;
      default:
        return AppTheme.textMuted;
    }
  }

  String get _typeLabel {
    switch (widget.entry.type as String) {
      case 'concept':
        return '[CONCEPT]';
      case 'how_it_works':
        return '[HOW_IT_WORKS]';
      case 'implementation_approach':
        return '[APPROACH]';
      case 'gotcha':
        return '[GOTCHA]';
      case 'question':
        return '[QUESTION]';
      case 'constraint':
        return '[CONSTRAINT]';
      case 'reference':
        return '[REFERENCE]';
      case 'prior_art':
        return '[PRIOR_ART]';
      default:
        return '[NOTE]';
    }
  }

  IconData get _methodIcon {
    switch (widget.entry.inputMethod as String) {
      case 'voice':
        return Icons.mic_outlined;
      case 'handwriting':
        return Icons.draw_outlined;
      case 'url_clip':
        return Icons.link_rounded;
      case 'image':
        return Icons.image_outlined;
      default:
        return Icons.edit_outlined;
    }
  }

  void _handleAccept() {
    HapticFeedback.mediumImpact();
    setState(() => _isAccepted = true);
    _acceptAnim.forward().then((_) => _acceptAnim.reverse());
    widget.onAccept?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasGap = widget.entry.introducesGap as bool;
    final resolvesQ = widget.entry.resolvesQuestion as bool;

    return Dismissible(
      key: ValueKey(widget.entry.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe right = accept
          _handleAccept();
          return false; // Don't remove, just mark accepted
        } else {
          // Swipe left = dismiss/skip
          HapticFeedback.lightImpact();
          widget.onDismiss?.call();
          return false;
        }
      },
      background: _buildSwipeBackground(
        color: AppTheme.success,
        icon: Icons.check_rounded,
        label: 'ACCEPT',
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: _buildSwipeBackground(
        color: AppTheme.textMuted,
        icon: Icons.skip_next_rounded,
        label: 'SKIP',
        alignment: Alignment.centerRight,
      ),
      child: ScaleTransition(
        scale: _acceptScale,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            decoration: BoxDecoration(
              color: _isAccepted
                  ? AppTheme.success.withAlpha(15)
                  : AppTheme.surface,
              border: Border.all(
                color: _isAccepted
                    ? AppTheme.success.withAlpha(120)
                    : hasGap
                    ? AppTheme.amber.withAlpha(120)
                    : AppTheme.border,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                splashColor: _typeColor.withAlpha(15),
                highlightColor: _typeColor.withAlpha(8),
                onLongPress: () => HapticFeedback.mediumImpact(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _typeColor.withAlpha(15),
                        border: Border(
                          bottom: BorderSide(color: AppTheme.gridLine),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _typeLabel,
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: _typeColor,
                              letterSpacing: 0.8,
                            ),
                          ),
                          if (_isAccepted) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.success.withAlpha(120),
                                ),
                              ),
                              child: const Text(
                                '✓ACCEPTED',
                                style: TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.success,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                          if (hasGap && !_isAccepted) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.amber.withAlpha(120),
                                ),
                              ),
                              child: const Text(
                                '!GAP',
                                style: TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.amber,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                          if (resolvesQ) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppTheme.success.withAlpha(120),
                                ),
                              ),
                              child: const Text(
                                '+RESOLVES_Q',
                                style: TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 8,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.success,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Icon(
                            _methodIcon,
                            size: 11,
                            color: AppTheme.textMuted,
                          ),
                        ],
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.entry.content as String,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTheme.textPrimary,
                              height: 1.6,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.1,
                            ),
                          ),
                          if (widget.entry.sourceUrl != null) ...[
                            const SizedBox(height: 8),
                            _buildSourceUrl(),
                          ],
                          const SizedBox(height: 8),
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeBackground({
    required Color color,
    required IconData icon,
    required String label,
    required Alignment alignment,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      color: color.withAlpha(30),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: alignment == Alignment.centerLeft
                ? [
                    Icon(icon, color: color, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ]
                : [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(icon, color: color, size: 18),
                  ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceUrl() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.link_rounded, size: 11, color: AppTheme.textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              widget.entry.sourceUrl as String,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.researchColor,
                letterSpacing: 0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final researchValue = widget.entry.researchValue as String;
    Color valueColor;
    switch (researchValue) {
      case 'high':
        valueColor = AppTheme.success;
        break;
      case 'medium':
        valueColor = AppTheme.amber;
        break;
      default:
        valueColor = AppTheme.textMuted;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            border: Border.all(color: valueColor.withAlpha(80)),
          ),
          child: Text(
            'VALUE:${researchValue.toUpperCase()}',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: valueColor,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Spacer(),
        Text(
          '${widget.entry.date} ${widget.entry.timestamp}',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 8,
            color: AppTheme.textMuted,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
