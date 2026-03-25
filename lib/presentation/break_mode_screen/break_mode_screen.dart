import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../services/terminal_effects_service.dart';
import '../../services/notification_service.dart';

class BreakModeScreen extends StatefulWidget {
  final int breakMinutes;
  final VoidCallback? onBreakEnd;

  const BreakModeScreen({super.key, this.breakMinutes = 5, this.onBreakEnd});

  @override
  State<BreakModeScreen> createState() => _BreakModeScreenState();
}

class _BreakModeScreenState extends State<BreakModeScreen>
    with SingleTickerProviderStateMixin {
  late int _secondsRemaining;
  late Timer _timer;
  final bool _isRunning = true;
  final TextEditingController _noteCtrl = TextEditingController();
  final List<String> _notes = [];
  late AnimationController _blinkController;
  late Animation<double> _blinkAnim;
  bool _notifiedOneMin = false;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.breakMinutes * 60;
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _blinkAnim = Tween<double>(begin: 0, end: 1).animate(_blinkController);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_isRunning) return;
      if (_secondsRemaining <= 0) {
        t.cancel();
        HapticFeedback.heavyImpact();
        _endBreak();
        return;
      }
      setState(() => _secondsRemaining--);

      // Notify at 1 minute remaining
      if (_secondsRemaining == 60 && !_notifiedOneMin) {
        _notifiedOneMin = true;
        NotificationService.instance.showBreakCountdown(1);
      }
    });
  }

  void _endBreak() {
    widget.onBreakEnd?.call();
    if (mounted) Navigator.pop(context);
  }

  void _skipBreak() {
    HapticFeedback.mediumImpact();
    _timer.cancel();
    _endBreak();
  }

  void _addNote() {
    final note = _noteCtrl.text.trim();
    if (note.isEmpty) return;
    setState(() {
      _notes.add(note);
      _noteCtrl.clear();
    });
    HapticFeedback.selectionClick();
  }

  @override
  void dispose() {
    _timer.cancel();
    _noteCtrl.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  String get _timeDisplay {
    final m = _secondsRemaining ~/ 60;
    final s = _secondsRemaining % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: ScanlineOverlay(
        child: GestureDetector(
          // Swipe up to skip break
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity != null &&
                details.primaryVelocity! < -300) {
              _showSkipConfirmation();
            }
          },
          child: Stack(
            children: [
              SafeArea(
                child: Column(
                  children: [
                    _buildHeader(),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildBreakTimer(),
                          const SizedBox(height: 16),
                          _buildSwipeHint(),
                          const SizedBox(height: 16),
                          _buildBreakMessage(),
                        ],
                      ),
                    ),
                    _buildNoteSection(),
                    _buildFooter(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwipeHint() {
    return const Text(
      '↑ swipe up to skip break',
      style: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 9,
        color: AppTheme.textMuted,
        letterSpacing: 0.5,
      ),
    );
  }

  void _showSkipConfirmation() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(180),
      builder: (ctx) => Dialog(
        backgroundColor: AppTheme.surface,
        shape: const RoundedRectangleBorder(),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.amber.withAlpha(120)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '> SKIP_BREAK?',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  color: AppTheme.amber,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Skipping breaks reduces focus quality.\nAre you sure?',
                style: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Center(
                          child: Text(
                            'CONTINUE',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _skipBreak();
                      },
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.amber),
                          color: AppTheme.amber.withAlpha(20),
                        ),
                        child: const Center(
                          child: Text(
                            'SKIP',
                            style: TextStyle(
                              fontFamily: 'JetBrains Mono',
                              fontSize: 11,
                              color: AppTheme.amber,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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
            '[BREAK_MODE]',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 13,
              color: AppTheme.amber,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          FadeTransition(
            opacity: _blinkAnim,
            child: const Text(
              '● ACTIVE',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.amber,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakTimer() {
    return Column(
      children: [
        const Text(
          '// BREAK_COUNTDOWN',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _timeDisplay,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 56,
            color: AppTheme.amber,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _secondsRemaining / (widget.breakMinutes * 60),
          backgroundColor: AppTheme.border,
          valueColor: const AlwaysStoppedAnimation(AppTheme.amber),
          minHeight: 3,
        ),
      ],
    );
  }

  Widget _buildBreakMessage() {
    final messages = [
      'Step away from the screen.',
      'Hydrate. Stretch. Breathe.',
      'Your brain needs this.',
      'The code will still be there.',
    ];
    final idx = (_secondsRemaining ~/ 30) % messages.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        messages[idx],
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 13,
          color: AppTheme.textSecondary,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '// ADD_BREAK_NOTE (optional)',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 10,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: TextField(
                    controller: _noteCtrl,
                    style: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Quick thought...',
                      hintStyle: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _addNote,
                child: Container(
                  width: 40,
                  height: 40,
                  color: AppTheme.surface,
                  child: const Icon(
                    Icons.add,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          if (_notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            ..._notes.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Text(
                      '> ',
                      style: TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 10,
                        color: AppTheme.primary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        n,
                        style: const TextStyle(
                          fontFamily: 'JetBrains Mono',
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: GestureDetector(
        onTap: _skipBreak,
        child: Container(
          width: double.infinity,
          height: 44,
          decoration: BoxDecoration(border: Border.all(color: AppTheme.amber)),
          child: const Center(
            child: Text(
              '> SKIP_BREAK',
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 12,
                color: AppTheme.amber,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
