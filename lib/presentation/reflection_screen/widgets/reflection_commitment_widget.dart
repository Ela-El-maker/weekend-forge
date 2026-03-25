import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class ReflectionCommitmentWidget extends StatefulWidget {
  final String commitment;
  final ValueChanged<String> onCommitmentChanged;

  const ReflectionCommitmentWidget({
    super.key,
    required this.commitment,
    required this.onCommitmentChanged,
  });

  @override
  State<ReflectionCommitmentWidget> createState() =>
      _ReflectionCommitmentWidgetState();
}

class _ReflectionCommitmentWidgetState
    extends State<ReflectionCommitmentWidget> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.commitment);
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(
          color: _isFocused ? AppTheme.primary.withAlpha(150) : AppTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: AppTheme.surfaceVariant,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '> DEBRIEF_INPUT:COMMITMENT',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'ONE_BEHAVIORAL_CHANGE_FOR_NEXT_SPRINT',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 8,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppTheme.gridLine),
          // Example
          Container(
            padding: const EdgeInsets.all(10),
            color: AppTheme.surfaceVariant,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '// NOT: "I will finish all stages"',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.error,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppTheme.error,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  '// BUT: "I will not start Stage N+1 until Stage N passes its DoD"',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 9,
                    color: AppTheme.success,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppTheme.gridLine),
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 4,
              minLines: 3,
              onChanged: widget.onCommitmentChanged,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.textPrimary,
                height: 1.6,
                letterSpacing: 0.2,
              ),
              decoration: const InputDecoration(
                hintText: '> ENTER_LOG_DATA...',
                hintStyle: TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.3,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
