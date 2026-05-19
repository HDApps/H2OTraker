import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Animatable water wave painter used inside liquid progress circle
class WaterWavePainter extends CustomPainter {
  final double progress;      // 0.0 – 1.0
  final double wavePhase;     // animation offset
  final double wavePhase2;
  final Color waveColor;
  final Color waveColor2;

  const WaterWavePainter({
    required this.progress,
    required this.wavePhase,
    required this.wavePhase2,
    this.waveColor = const Color(0xFF29B6F6),
    this.waveColor2 = const Color(0xFF00E5FF),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final waterLevel = size.height * (1 - clampedProgress);

    _drawWave(canvas, size, waterLevel, wavePhase, waveColor.withOpacity(0.7), amplitude: 10);
    _drawWave(canvas, size, waterLevel + 4, wavePhase2, waveColor2.withOpacity(0.5), amplitude: 8);
  }

  void _drawWave(Canvas canvas, Size size, double level, double phase,
      Color color, {double amplitude = 10}) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final y = level +
          amplitude * sin((x / size.width * 2 * pi) + phase) +
          (amplitude * 0.4) * sin((x / size.width * 4 * pi) + phase * 1.3);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WaterWavePainter old) =>
      old.progress != progress ||
      old.wavePhase != wavePhase ||
      old.wavePhase2 != wavePhase2;
}

/// Full circular liquid progress widget
class LiquidProgressCircle extends StatefulWidget {
  final double progress;
  final double size;
  final Widget? child;

  const LiquidProgressCircle({
    super.key,
    required this.progress,
    this.size = 220,
    this.child,
  });

  @override
  State<LiquidProgressCircle> createState() => _LiquidProgressCircleState();
}

class _LiquidProgressCircleState extends State<LiquidProgressCircle>
    with TickerProviderStateMixin {
  late final AnimationController _waveCtrl;
  late final AnimationController _waveCtrl2;
  late final AnimationController _fillCtrl;
  late Animation<double> _fillAnim;
  double _lastProgress = 0;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 3))..repeat();
    _waveCtrl2 = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
    _fillCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
    _fillAnim = Tween<double>(begin: 0, end: widget.progress)
        .animate(CurvedAnimation(parent: _fillCtrl, curve: Curves.easeOutCubic));
    _lastProgress = widget.progress;
    _fillCtrl.forward();
  }

  @override
  void didUpdateWidget(LiquidProgressCircle old) {
    super.didUpdateWidget(old);
    if (old.progress != widget.progress) {
      _fillAnim = Tween<double>(begin: _lastProgress, end: widget.progress)
          .animate(CurvedAnimation(parent: _fillCtrl, curve: Curves.easeOutCubic));
      _lastProgress = widget.progress;
      _fillCtrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _waveCtrl2.dispose();
    _fillCtrl.dispose();
    super.dispose();
  }

  Color _waterColor(double p) {
    if (p < 0.25) return AppColors.waterLow;
    if (p < 0.5) return AppColors.waterMid;
    if (p < 0.9) return AppColors.waterGood;
    return AppColors.waterFull;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveCtrl, _waveCtrl2, _fillCtrl]),
      builder: (_, __) {
        final progress = _fillAnim.value.clamp(0.0, 1.0);
        final color = _waterColor(progress);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.35),
                      blurRadius: 30,
                      spreadRadius: 8,
                    ),
                  ],
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E3A5F), Color(0xFF0A1A30)],
                  ),
                ),
              ),
              // Clip to circle and paint waves
              ClipOval(
                child: CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: WaterWavePainter(
                    progress: progress,
                    wavePhase: _waveCtrl.value * 2 * pi,
                    wavePhase2: _waveCtrl2.value * 2 * pi,
                    waveColor: color,
                    waveColor2: color.withBlue(255),
                  ),
                ),
              ),
              // Frosted glass overlay + child
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: widget.child,
                  ),
                ),
              ),
              // Progress ring border
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _RingPainter(progress: progress, color: color),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  const _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    // Background ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withOpacity(0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
