import 'dart:math';
import 'package:flutter/material.dart';

/// ASCII scanline overlay painter for terminal aesthetic
class ScanlinePainter extends CustomPainter {
  final double opacity;
  final int lineSpacing;

  const ScanlinePainter({this.opacity = 0.04, this.lineSpacing = 3});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withAlpha((opacity * 255).toInt())
      ..strokeWidth = 1.0;

    for (double y = 0; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(ScanlinePainter oldDelegate) =>
      oldDelegate.opacity != opacity || oldDelegate.lineSpacing != lineSpacing;
}

/// Scanline overlay widget — wraps any child with CRT scanline effect
class ScanlineOverlay extends StatelessWidget {
  final Widget child;
  final double opacity;
  final int lineSpacing;

  const ScanlineOverlay({
    super.key,
    required this.child,
    this.opacity = 0.04,
    this.lineSpacing = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: ScanlinePainter(
                opacity: opacity,
                lineSpacing: lineSpacing,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Glitch effect widget — applies random horizontal offset on state transitions
class GlitchTransition extends StatefulWidget {
  final Widget child;
  final bool trigger;
  final Duration duration;

  const GlitchTransition({
    super.key,
    required this.child,
    required this.trigger,
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  State<GlitchTransition> createState() => _GlitchTransitionState();
}

class _GlitchTransitionState extends State<GlitchTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();
  double _offsetX = 0;
  double _offsetY = 0;
  bool _showGlitch = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.addListener(_updateGlitch);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _showGlitch = false;
          _offsetX = 0;
          _offsetY = 0;
        });
        _controller.reset();
      }
    });
  }

  void _updateGlitch() {
    if (_controller.value < 0.7) {
      final progress = _controller.value;
      final intensity = (sin(progress * pi * 6) * (1 - progress)).abs();
      setState(() {
        _showGlitch = intensity > 0.1;
        _offsetX = _showGlitch
            ? (_random.nextDouble() - 0.5) * 8 * intensity
            : 0;
        _offsetY = _showGlitch
            ? (_random.nextDouble() - 0.5) * 2 * intensity
            : 0;
      });
    }
  }

  @override
  void didUpdateWidget(GlitchTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Transform.translate(
          offset: Offset(_offsetX, _offsetY),
          child: widget.child,
        ),
        if (_showGlitch) ...[
          // Red channel shift
          Positioned.fill(
            child: IgnorePointer(
              child: Transform.translate(
                offset: Offset(_offsetX * 1.5, 0),
                child: Opacity(
                  opacity: 0.15,
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      1,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
          // Green channel shift
          Positioned.fill(
            child: IgnorePointer(
              child: Transform.translate(
                offset: Offset(-_offsetX * 0.8, _offsetY * 0.5),
                child: Opacity(
                  opacity: 0.1,
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Blinking cursor widget — terminal-style blinking underscore or block
class BlinkingCursor extends StatefulWidget {
  final Color color;
  final double fontSize;
  final String cursorChar;
  final bool visible;

  const BlinkingCursor({
    super.key,
    required this.color,
    this.fontSize = 36,
    this.cursorChar = '_',
    this.visible = true,
  });

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Opacity(
          opacity: _controller.value > 0.5 ? 1.0 : 0.0,
          child: Text(
            widget.cursorChar,
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w700,
              color: widget.color,
              height: 1.0,
            ),
          ),
        );
      },
    );
  }
}
