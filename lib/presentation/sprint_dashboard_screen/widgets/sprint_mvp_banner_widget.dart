import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class SprintMvpBannerWidget extends StatefulWidget {
  const SprintMvpBannerWidget({super.key});

  @override
  State<SprintMvpBannerWidget> createState() => _SprintMvpBannerWidgetState();
}

class _SprintMvpBannerWidgetState extends State<SprintMvpBannerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
    _slideAnimation = Tween<double>(
      begin: -1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _slideAnimation.value * 60),
        child: child,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(
            top: BorderSide(color: AppTheme.error, width: 1),
            bottom: BorderSide(color: AppTheme.gridLine),
          ),
        ),
        child: const Row(
          children: [
            Text(
              '!!! ',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
              ),
            ),
            Text(
              '[MVP_MODE]',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.error,
                letterSpacing: 0.8,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'SHIP_SOMETHING_THAT_WORKS. CUT_EVERYTHING_ELSE.',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.error,
                  letterSpacing: 0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
