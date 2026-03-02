import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';

class AnimatedTimer extends StatelessWidget {
  final String time;

  const AnimatedTimer({super.key, required this.time});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: time.split('').asMap().entries.map((entry) {
        final char = entry.value;
        final index = entry.key;

        final baseStyle = GoogleFonts.playfairDisplay(
          fontSize: 54.sp,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

        if (char == '.') {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: Text('.', style: baseStyle.copyWith(fontSize: 48.sp)),
          );
        }

        return AnimatedSwitcher(
          duration: 300.ms,
          transitionBuilder: (child, animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.2),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: Text(
            char,
            key: ValueKey('timer-char-$index-$char'),
            style: baseStyle,
          ),
        );
      }).toList(),
    );
  }
}
