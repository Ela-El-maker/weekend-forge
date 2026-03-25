import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../theme/app_theme.dart';
import '../../../services/terminal_effects_service.dart';

class SprintTimerWidget extends StatefulWidget {
  final int secondsRemaining;
  final bool isRunning;
  final int pomodoroCount;
  final int totalPomodoros;
  final VoidCallback onToggle;
  final bool isMvpMode;

  const SprintTimerWidget({
    super.key,
    required this.secondsRemaining,
    required this.isRunning,
    required this.pomodoroCount,
    required this.totalPomodoros,
    required this.onToggle,
    required this.isMvpMode,
  });

  @override
  State<SprintTimerWidget> createState() => _SprintTimerWidgetState();
}

class _SprintTimerWidgetState extends State<SprintTimerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pauseBlinkController;
  late Animation<double> _pauseBlinkAnimation;
  bool _glitchTrigger = false;

  @override
  void initState() {
    super.initState();
    _pauseBlinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    _pauseBlinkAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _pauseBlinkController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(SprintTimerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger glitch on running state change
    if (oldWidget.isRunning != widget.isRunning) {
      setState(() => _glitchTrigger = !_glitchTrigger);
    }
  }

  @override
  void dispose() {
    _pauseBlinkController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isLow = widget.secondsRemaining <= 5 * 60;
    final timerColor = widget.isMvpMode
        ? AppTheme.error
        : isLow
        ? AppTheme.amber
        : AppTheme.primary;

    return GlitchTransition(
      trigger: _glitchTrigger,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: timerColor.withAlpha(150), width: 1),
        ),
        child: ScanlineOverlay(
          opacity: 0.05,
          lineSpacing: 4,
          child: Column(
            children: [
              // Header bar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: timerColor.withAlpha(15),
                  border: const Border(
                    bottom: BorderSide(color: AppTheme.gridLine),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      widget.isRunning
                          ? '> T-MINUS // TIME_REMAINING'
                          : '// PAUSED',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: widget.isRunning
                            ? timerColor
                            : AppTheme.textMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const Spacer(),
                    _buildPomodoroDots(timerColor),
                  ],
                ),
              ),
              // Timer display
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                child: Column(
                  children: [
                    // Timer row with blinking cursor
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        AnimatedBuilder(
                          animation: _pauseBlinkAnimation,
                          builder: (context, child) {
                            return Opacity(
                              opacity: widget.isRunning
                                  ? 1.0
                                  : _pauseBlinkAnimation.value,
                              child: child,
                            );
                          },
                          child: Text(
                            _formatTime(widget.secondsRemaining),
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 36,
                              fontWeight: FontWeight.w700,
                              color: timerColor,
                              letterSpacing: 2.0,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        // Blinking cursor — visible when running
                        BlinkingCursor(
                          color: timerColor,
                          fontSize: 36,
                          cursorChar: '_',
                          visible: widget.isRunning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        widget.onToggle();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: widget.isRunning
                              ? AppTheme.surfaceVariant
                              : timerColor.withAlpha(30),
                          border: Border.all(
                            color: widget.isRunning
                                ? AppTheme.border
                                : timerColor,
                          ),
                        ),
                        child: Text(
                          widget.isRunning ? '|| PAUSE' : '> RESUME',
                          style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: widget.isRunning
                                ? AppTheme.textSecondary
                                : timerColor,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPomodoroDots(Color color) {
    return Row(
      children: List.generate(widget.totalPomodoros, (i) {
        final isDone = i < widget.pomodoroCount - 1;
        final isCurrent = i == widget.pomodoroCount - 1;
        return Padding(
          padding: const EdgeInsets.only(left: 3),
          child: Container(
            width: isCurrent ? 12 : 6,
            height: 6,
            color: isDone
                ? color.withAlpha(100)
                : isCurrent
                ? color
                : AppTheme.surfaceVariant,
          ),
        );
      }),
    );
  }
}
