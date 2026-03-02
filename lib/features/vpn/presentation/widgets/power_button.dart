import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

class PowerButton extends StatefulWidget {
  final bool isConnected;
  final VoidCallback onTap;

  const PowerButton({
    super.key,
    required this.isConnected,
    required this.onTap,
  });

  @override
  State<PowerButton> createState() => _PowerButtonState();
}

class _PowerButtonState extends State<PowerButton>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PowerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isConnected != oldWidget.isConnected) {
      _rotationController.duration = widget.isConnected
          ? const Duration(seconds: 12)
          : const Duration(seconds: 30);
      _rotationController.repeat();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Concentric Ticks
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return CustomPaint(
                size: Size(250.w, 250.w),
                painter: TickCirclePainter(
                  animationValue: _rotationController.value,
                  isConnected: widget.isConnected,
                ),
              );
            },
          ),

          // Outer Glow
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              final scale = 1.0 + (_pulseController.value * 0.05);
              return Container(
                width: 120.w * scale,
                height: 120.w * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(
                    widget.isConnected ? 0.15 : 0.05,
                  ),
                ),
              );
            },
          ),

          // Center Button
          Container(
            width: 90.w,
            height: 90.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF141A2B),
              border: Border.all(
                color: widget.isConnected
                    ? AppColors.primary
                    : const Color(0xFF2A3A5C),
                width: 2.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(
                    widget.isConnected ? 0.8 : 0.3,
                  ),
                  blurRadius: widget.isConnected ? 30.r : 15.r,
                  spreadRadius: widget.isConnected ? 5.r : 0,
                ),
              ],
            ),
            child:
                Icon(Icons.power_settings_new, color: Colors.white, size: 36.sp)
                    .animate(target: widget.isConnected ? 1 : 0)
                    .tint(color: Colors.white)
                    .shimmer(duration: 2.seconds),
          ),
        ],
      ),
    );
  }
}

class TickCirclePainter extends CustomPainter {
  final double animationValue;
  final bool isConnected;

  TickCirclePainter({required this.animationValue, required this.isConnected});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 100.w; // Reduced from 115.w
    final tickCount = 100; // Slightly reduced to maintain spacing

    final paint = Paint()
      ..color = isConnected
          ? AppColors.primary.withOpacity(0.4)
          : Colors.white.withOpacity(0.12)
      ..strokeWidth = 1.0.w
      ..strokeCap = StrokeCap.round;

    final rotationOffset = animationValue * 2 * math.pi;
    final stepAngle = (2 * math.pi) / tickCount;
    final tickLength = 12.w;

    for (int j = 0; j < tickCount; j++) {
      final angle = j * stepAngle + rotationOffset;

      final startPt = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final endPt = Offset(
        center.dx + (radius + tickLength) * math.cos(angle),
        center.dy + (radius + tickLength) * math.sin(angle),
      );

      canvas.drawLine(startPt, endPt, paint);
    }
  }

  @override
  bool shouldRepaint(covariant TickCirclePainter oldDelegate) =>
      oldDelegate.animationValue != animationValue ||
      oldDelegate.isConnected != isConnected;
}
