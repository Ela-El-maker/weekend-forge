import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant,
                border: Border.all(color: AppTheme.border, width: 1),
              ),
              child: Icon(icon, size: 32, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              '// ${title.toUpperCase()}',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppTheme.textSecondary,
                letterSpacing: 0.3,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: 24),
              GestureDetector(
                onTap: onCta,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    border: Border.all(color: AppTheme.primary, width: 1),
                  ),
                  child: Text(
                    '> ${ctaLabel!.toUpperCase()}',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Terminal-styled empty state with ASCII art, typewriter prompt, and optional CTA.
/// Used for Vault, History, Decision Log, and Build Log when no entries exist.
class TerminalEmptyState extends StatefulWidget {
  final String systemLabel;
  final String message;
  final List<String> asciiLines;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const TerminalEmptyState({
    super.key,
    required this.systemLabel,
    required this.message,
    this.asciiLines = const [],
    this.ctaLabel,
    this.onCta,
  });

  @override
  State<TerminalEmptyState> createState() => _TerminalEmptyStateState();
}

class _TerminalEmptyStateState extends State<TerminalEmptyState>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _cursor;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
    _cursor = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // System label
            Text(
              widget.systemLabel,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 9,
                color: AppTheme.textMuted,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            // ASCII art block
            if (widget.asciiLines.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: widget.asciiLines
                      .map(
                        (line) => Text(
                          line,
                          style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 10,
                            color: AppTheme.textMuted,
                            height: 1.4,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],
            // Message
            Text(
              widget.message,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.textSecondary,
                height: 1.7,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 16),
            // Blinking prompt
            AnimatedBuilder(
              animation: _cursor,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '> ',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 14,
                    color: _cursor.value > 0.5
                        ? AppTheme.primary
                        : Colors.transparent,
                  ),
                ],
              ),
            ),
            if (widget.ctaLabel != null && widget.onCta != null) ...[
              const SizedBox(height: 24),
              GestureDetector(
                onTap: widget.onCta,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryContainer,
                    border: Border.all(color: AppTheme.primary),
                  ),
                  child: Text(
                    '> ${widget.ctaLabel!.toUpperCase()}',
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
