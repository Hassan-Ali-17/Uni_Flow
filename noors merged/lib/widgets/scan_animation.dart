import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_animations.dart';

class ScanAnimation extends StatefulWidget {
  final bool active;
  final Widget child;

  const ScanAnimation({
    super.key,
    required this.active,
    required this.child,
  });

  @override
  State<ScanAnimation> createState() => _ScanAnimationState();
}

class _ScanAnimationState extends State<ScanAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimations.scanning,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.active) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ScanAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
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
        widget.child,
        if (widget.active)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Stack(
                  children: [
                    // A subtle scanning laser overlay
                    Align(
                      alignment: Alignment(0, (_animation.value * 2) - 1),
                      child: Container(
                        height: 4,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cyberCyan.withOpacity(0.8),
                              blurRadius: 12,
                              spreadRadius: 3,
                            ),
                          ],
                          gradient: LinearGradient(
                            colors: [
                              AppColors.cyberCyan.withOpacity(0.01),
                              AppColors.cyberCyan,
                              AppColors.cyberCyan.withOpacity(0.01),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Translucent scan glow shading
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: _animation.value * MediaQuery.of(context).size.height,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.cyberCyan.withOpacity(0.0),
                              AppColors.cyberCyan.withOpacity(0.03),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}
