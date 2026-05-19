import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Reusable gradient button with ripple and shimmer
class GradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final double height;
  final double? width;
  final double borderRadius;
  final TextStyle? textStyle;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.gradient,
    this.height = 54,
    this.width,
    this.borderRadius = 16,
    this.textStyle,
    this.isLoading = false,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _scaleAnim = Tween<double>(begin: 1, end: 0.96)
        .animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = widget.gradient ?? AppColors.oceanGradient;

    return GestureDetector(
      onTapDown: (_) => _scaleCtrl.forward(),
      onTapUp: (_) {
        _scaleCtrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _scaleCtrl.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.aqua.withOpacity(0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: widget.isLoading
              ? const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label,
                      style: widget.textStyle ??
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Quick-add water amount button with ripple
class QuickAddButton extends StatefulWidget {
  final int amountMl;
  final VoidCallback onTap;
  final bool isCustom;

  const QuickAddButton({
    super.key,
    required this.amountMl,
    required this.onTap,
    this.isCustom = false,
  });

  @override
  State<QuickAddButton> createState() => _QuickAddButtonState();
}

class _QuickAddButtonState extends State<QuickAddButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rippleCtrl;
  late Animation<double> _ripple;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _rippleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _ripple = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 0.6, end: 0)
        .animate(CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _rippleCtrl.dispose();
    super.dispose();
  }

  void _onTap() {
    _rippleCtrl.forward(from: 0);
    widget.onTap();
  }

  String get _label {
    if (widget.isCustom) return 'Custom\nAmount';
    final ml = widget.amountMl;
    return ml >= 1000 ? '${ml ~/ 1000}L\n+${ml}ml' : '+${ml}ml';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _rippleCtrl,
        builder: (_, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              child!,
              if (_rippleCtrl.isAnimating)
                Opacity(
                  opacity: _opacity.value,
                  child: Container(
                    width: 80 * (1 + _ripple.value * 0.3),
                    height: 80 * (1 + _ripple.value * 0.3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.aqua, width: 2),
                    ),
                  ),
                ),
            ],
          );
        },
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: widget.isCustom
                ? AppColors.sunsetGradient
                : AppColors.glowGradient,
            boxShadow: [
              BoxShadow(
                color: (widget.isCustom ? AppColors.lavender : AppColors.aqua)
                    .withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
