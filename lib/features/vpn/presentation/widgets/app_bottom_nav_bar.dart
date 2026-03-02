import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../pages/speed_test_page.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.h,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Constant straight background
          Container(
            height: 70.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0D121F),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                  width: 1.2,
                ),
              ),
            ),
          ),

          // Navigation Items
          Container(
            height: 75.h,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _navItem(
                      currentIndex == 0
                          ? IconsaxPlusBold.home_1
                          : IconsaxPlusLinear.home_1,
                      "Home",
                      currentIndex == 0,
                      () => onTap(0),
                    ),
                    SizedBox(width: 40.w),
                    _navItem(
                      currentIndex == 1
                          ? IconsaxPlusBold.global
                          : IconsaxPlusLinear.global,
                      "Server",
                      currentIndex == 1,
                      () => onTap(1),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _navItem(
                      currentIndex == 3
                          ? IconsaxPlusBold.crown
                          : IconsaxPlusLinear.crown,
                      "Premium",
                      currentIndex == 3,
                      () => onTap(3),
                    ),
                    SizedBox(width: 40.w),
                    _navItem(
                      currentIndex == 4
                          ? IconsaxPlusBold.user
                          : IconsaxPlusLinear.user,
                      "Profile",
                      currentIndex == 4,
                      () => onTap(4),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Center Action Button (Shield/Gauge)
          Positioned(
            top: 8.h,
            child:
                GestureDetector(
                      onTap: () {
                        if (currentIndex == 2) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SpeedTestPage(),
                          ),
                        );
                      },
                      child: Container(
                        width: 64.w,
                        height: 64.w,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                        child: Icon(
                          IconsaxPlusBold.speedometer,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.08, 1.08),
                      duration: 2.seconds,
                    ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: active ? AppColors.primary : AppColors.textSecondary,
            size: 22.sp,
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: active ? AppColors.primary : AppColors.textSecondary,
              fontWeight: active ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
