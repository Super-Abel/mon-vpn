import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class SpeedGauge extends StatefulWidget {
  final double speed;
  final String label;

  const SpeedGauge({super.key, required this.speed, this.label = "Uploading"});

  @override
  State<SpeedGauge> createState() => _SpeedGaugeState();
}

class _SpeedGaugeState extends State<SpeedGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 1500.ms);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(SpeedGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speed != widget.speed) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280.w,
      height: 280.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Gauge Background & Graduations
          CustomPaint(size: Size(280.w, 280.w), painter: GaugePainter()),

          // Speed Text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 4.h),
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  final currentSpeed = widget.speed * _animation.value;
                  return Text(
                    currentSpeed.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 42.sp,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  );
                },
              ),
              Text(
                "Mbps",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          // Needle
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              // Map speed (0-100) to angle (-135 to 135 degrees)
              final angle =
                  (((widget.speed * _animation.value) / 100) * 270 - 135) *
                  math.pi /
                  180;
              return Transform.rotate(
                angle: angle,
                child: CustomPaint(
                  size: Size(280.w, 280.w),
                  painter: NeedlePainter(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class GaugePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.w
      ..strokeCap = StrokeCap.round;

    // Draw background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 10.w),
      135 * math.pi / 180,
      270 * math.pi / 180,
      false,
      bgPaint,
    );

    // Draw Graduations
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final labels = ["0", "20", "50", "100", "200", "300", "500", "750", "1G"];

    for (int i = 0; i < labels.length; i++) {
      final angle = (135 + (i * 270 / (labels.length - 1))) * math.pi / 180;
      final start = Offset(
        center.dx + (radius - 25.w) * math.cos(angle),
        center.dy + (radius - 25.w) * math.sin(angle),
      );
      final end = Offset(
        center.dx + (radius - 15.w) * math.cos(angle),
        center.dy + (radius - 15.w) * math.sin(angle),
      );

      canvas.drawLine(
        start,
        end,
        Paint()
          ..color = Colors.white.withOpacity(0.2)
          ..strokeWidth = 2,
      );

      // Labels
      if (i % 2 == 0 || i == labels.length - 1) {
        textPainter.text = TextSpan(
          text: labels[i],
          style: TextStyle(color: AppColors.textSecondary, fontSize: 10.sp),
        );
        textPainter.layout();
        final labelOffset = Offset(
          center.dx + (radius - 45.w) * math.cos(angle) - textPainter.width / 2,
          center.dy +
              (radius - 45.w) * math.sin(angle) -
              textPainter.height / 2,
        );
        textPainter.paint(canvas, labelOffset);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NeedlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final needlePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 4.w
      ..strokeCap = StrokeCap.round;

    final end = Offset(center.dx, center.dy - (radius - 15.w));

    canvas.drawLine(center, end, needlePaint);

    // Needle Center Circle
    canvas.drawCircle(center, 6.w, Paint()..color = AppColors.primary);
    canvas.drawCircle(center, 3.w, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
