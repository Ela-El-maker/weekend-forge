import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';

class FridayReviewSectionWidget extends StatefulWidget {
  final int sectionNumber;
  final String title;
  final String subtitle;
  final bool isAccepted;
  final Widget child;

  const FridayReviewSectionWidget({
    super.key,
    required this.sectionNumber,
    required this.title,
    required this.subtitle,
    required this.isAccepted,
    required this.child,
  });

  @override
  State<FridayReviewSectionWidget> createState() =>
      _FridayReviewSectionWidgetState();
}

class _FridayReviewSectionWidgetState extends State<FridayReviewSectionWidget> {
  late bool _accepted;
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    _accepted = widget.isAccepted;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(
          color: _accepted ? AppTheme.success.withAlpha(80) : AppTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          Container(height: 1, color: AppTheme.gridLine),
          Padding(padding: const EdgeInsets.all(12), child: widget.child),
          if (!_accepted || _showActions) _buildActionBar(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: _accepted
          ? AppTheme.success.withAlpha(10)
          : AppTheme.surfaceVariant,
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: _accepted
                  ? AppTheme.success.withAlpha(30)
                  : AppTheme.surfaceElevated,
              border: Border.all(
                color: _accepted
                    ? AppTheme.success.withAlpha(120)
                    : AppTheme.border,
              ),
            ),
            child: Center(
              child: _accepted
                  ? const Icon(Icons.check, size: 12, color: AppTheme.success)
                  : Text(
                      '${widget.sectionNumber}',
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _accepted ? AppTheme.success : AppTheme.textPrimary,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 8,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _showActions = !_showActions);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.border),
              ),
              child: const Text(
                '...',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.gridLine)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          _ActionBtn(
            label: 'ACCEPT',
            color: AppTheme.success,
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _accepted = true;
                _showActions = false;
              });
            },
          ),
          const SizedBox(width: 6),
          _ActionBtn(
            label: 'REWRITE',
            color: AppTheme.primary,
            onTap: () => HapticFeedback.selectionClick(),
          ),
          const SizedBox(width: 6),
          _ActionBtn(
            label: 'FLAG_RISK',
            color: AppTheme.amber,
            onTap: () => HapticFeedback.selectionClick(),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(15),
          border: Border.all(color: color.withAlpha(100)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
