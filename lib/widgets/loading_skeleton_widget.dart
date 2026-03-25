import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LoadingSkeletonWidget extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const LoadingSkeletonWidget({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 0,
  });

  @override
  State<LoadingSkeletonWidget> createState() => _LoadingSkeletonWidgetState();
}

class _LoadingSkeletonWidgetState extends State<LoadingSkeletonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _blinkAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _blinkAnimation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          color: AppTheme.primary.withAlpha(
            (_blinkAnimation.value * 30).toInt(),
          ),
        );
      },
    );
  }
}

class SkeletonCardWidget extends StatelessWidget {
  const SkeletonCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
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
              const LoadingSkeletonWidget(width: 80, height: 16),
              const Spacer(),
              const LoadingSkeletonWidget(width: 60, height: 16),
            ],
          ),
          const SizedBox(height: 10),
          const LoadingSkeletonWidget(width: double.infinity, height: 12),
          const SizedBox(height: 4),
          const LoadingSkeletonWidget(width: 200, height: 12),
          const SizedBox(height: 14),
          const LoadingSkeletonWidget(width: double.infinity, height: 4),
        ],
      ),
    );
  }
}

/// Terminal-styled shimmer loader for full-screen data fetch states.
/// Shows pulsing green bars with a typewriter-style header.
class TerminalShimmerLoader extends StatefulWidget {
  final String? label;
  final int rowCount;

  const TerminalShimmerLoader({super.key, this.label, this.rowCount = 4});

  @override
  State<TerminalShimmerLoader> createState() => _TerminalShimmerLoaderState();
}

class _TerminalShimmerLoaderState extends State<TerminalShimmerLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.15,
      end: 0.55,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.label != null) ...[
              Text(
                '> ${widget.label!.toUpperCase()}...',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 10,
                  color: AppTheme.primary.withAlpha(
                    (_pulse.value * 255).toInt(),
                  ),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
            ],
            ...List.generate(widget.rowCount, (i) => _buildShimmerRow(i)),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerRow(int index) {
    // Stagger widths for visual variety
    final widths = [1.0, 0.75, 0.9, 0.6, 0.85, 0.7, 0.95, 0.65];
    final w = widths[index % widths.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        height: 12,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.primary.withAlpha(
            (_pulse.value * 255 * 0.35 * w).toInt(),
          ),
        ),
      ),
    );
  }
}

/// Shimmer card for list items during loading
class TerminalShimmerCard extends StatefulWidget {
  const TerminalShimmerCard({super.key});

  @override
  State<TerminalShimmerCard> createState() => _TerminalShimmerCardState();
}

class _TerminalShimmerCardState extends State<TerminalShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.1,
      end: 0.45,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(
            color: AppTheme.primary.withAlpha(
              (_pulse.value * 255 * 0.3).toInt(),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _bar(80, _pulse.value),
                const Spacer(),
                _bar(50, _pulse.value),
              ],
            ),
            const SizedBox(height: 10),
            _bar(double.infinity, _pulse.value),
            const SizedBox(height: 6),
            _bar(160, _pulse.value * 0.7),
            const SizedBox(height: 10),
            _bar(double.infinity, _pulse.value * 0.4, height: 3),
          ],
        ),
      ),
    );
  }

  Widget _bar(double width, double alpha, {double height = 11}) {
    return Container(
      width: width,
      height: height,
      color: AppTheme.primary.withAlpha((alpha * 255).toInt()),
    );
  }
}

/// Full-screen shimmer loader showing multiple shimmer cards
class TerminalShimmerList extends StatelessWidget {
  final String? label;
  final int count;

  const TerminalShimmerList({super.key, this.label, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TerminalShimmerLoader(label: label, rowCount: 1),
          ),
        ...List.generate(
          count,
          (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TerminalShimmerCard(),
          ),
        ),
      ],
    );
  }
}
