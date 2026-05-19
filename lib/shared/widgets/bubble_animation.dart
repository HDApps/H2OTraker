import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Floating animated bubbles background overlay
class BubbleAnimation extends StatefulWidget {
  final int count;
  final Widget child;

  const BubbleAnimation({super.key, this.count = 8, required this.child});

  @override
  State<BubbleAnimation> createState() => _BubbleAnimationState();
}

class _BubbleAnimationState extends State<BubbleAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Bubble> _bubbles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))..repeat();
    _bubbles = List.generate(widget.count, (_) => _Bubble.random(_random));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                painter: _BubblePainter(
                    bubbles: _bubbles, progress: _ctrl.value),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble {
  final double x;        // 0–1 horizontal
  final double startY;   // 0–1 start vertical (bottom area)
  final double size;
  final double speed;    // multiplier
  final double opacity;

  const _Bubble({
    required this.x,
    required this.startY,
    required this.size,
    required this.speed,
    required this.opacity,
  });

  factory _Bubble.random(Random r) => _Bubble(
        x: r.nextDouble(),
        startY: 0.5 + r.nextDouble() * 0.5,
        size: 4 + r.nextDouble() * 10,
        speed: 0.4 + r.nextDouble() * 0.6,
        opacity: 0.1 + r.nextDouble() * 0.25,
      );
}

class _BubblePainter extends CustomPainter {
  final List<_Bubble> bubbles;
  final double progress;

  const _BubblePainter({required this.bubbles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in bubbles) {
      final t = ((progress * b.speed) + b.startY) % 1.0;
      final y = size.height * (1 - t);
      final x = size.width * b.x +
          sin(t * 2 * pi + b.x * 10) * 12;

      final paint = Paint()
        ..color = AppColors.aquaLight.withOpacity(b.opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      canvas.drawCircle(Offset(x, y), b.size, paint);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.progress != progress;
}

/// Animated number counter widget
class AnimatedCounter extends StatefulWidget {
  final int value;
  final TextStyle? style;
  final String suffix;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  int _oldValue = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _anim = Tween<double>(begin: 0, end: widget.value.toDouble())
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void didUpdateWidget(AnimatedCounter old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _oldValue = old.value;
      _anim = Tween<double>(
              begin: _oldValue.toDouble(), end: widget.value.toDouble())
          .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Text(
          '${_anim.value.toInt()}${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
