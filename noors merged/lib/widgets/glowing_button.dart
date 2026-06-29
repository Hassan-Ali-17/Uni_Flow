import 'package:flutter/material.dart';
import '../core/theme/app_radii.dart';
import '../core/theme/app_gradients.dart';
import '../core/theme/app_animations.dart';

class GlowingButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final LinearGradient? gradient;
  final Color? glowColor;
  final IconData? icon;
  final bool loading;
  final double? width;

  const GlowingButton({
    super.key,
    required this.text,
    required this.onTap,
    this.gradient,
    this.glowColor,
    this.icon,
    this.loading = false,
    this.width,
  });

  @override
  State<GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.quick,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.spring),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!widget.loading) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (!widget.loading) {
      _controller.reverse();
      widget.onTap();
    }
  }

  void _onTapCancel() {
    if (!widget.loading) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasGlow = widget.glowColor != null;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: AppAnimations.quick,
          width: widget.width,
          height: 52,
          decoration: BoxDecoration(
            gradient: widget.gradient ?? AppGradients.blueCyan,
            borderRadius: AppRadii.radiusMd,
            boxShadow: hasGlow
                ? [
                    BoxShadow(
                      color: widget.glowColor!.withOpacity(0.3),
                      blurRadius: 16,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
          child: Center(
            child: widget.loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
