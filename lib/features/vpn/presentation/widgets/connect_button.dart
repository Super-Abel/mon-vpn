import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';

class ConnectButton extends StatelessWidget {
  final bool isConnected;
  final VoidCallback onTap;

  const ConnectButton({
    super.key,
    required this.isConnected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse Animation
          if (!isConnected)
            Container(
                  width: 140.w,
                  height: 140.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.1),
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat())
                .scaleXY(begin: 1.0, end: 1.4, duration: 2.seconds)
                .fadeOut(duration: 2.seconds),

          // Outer Glow
          Container(
            width: 100.w,
            height: 100.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isConnected ? AppColors.success : AppColors.primary)
                      .withOpacity(0.3),
                  blurRadius: 30.r,
                  spreadRadius: 10.r,
                ),
              ],
            ),
          ),

          // Main Button
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.connectButton,
              border: Border.all(
                color: isConnected ? AppColors.success : AppColors.primary,
                width: 3.w,
              ),
            ),
            child: Icon(
              LucideIcons.power,
              color: isConnected ? AppColors.success : AppColors.textPrimary,
              size: 32.sp,
            ),
          ),
        ],
      ),
    );
  }
}
