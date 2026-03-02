import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:country_flags/country_flags.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';
import '../widgets/power_button.dart';
import '../widgets/animated_timer.dart';
import '../widgets/segmented_progress_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'server_selection_page.dart';
import '../../domain/entities/vpn_server.dart';
import '../providers/vpn_provider.dart';
import 'speed_test_page.dart';
import 'premium_page.dart';
import 'profile_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No top-level watch of vpnStateProvider to avoid full-page rebuilds.
    // Rebuilds are localized using Consumers.

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Subtle Grid Pattern
          Positioned.fill(
            child: RepaintBoundary(
              child: Opacity(
                opacity: 0.05,
                child: CustomPaint(painter: GridPainter()),
              ),
            ),
          ),

          // Background World Map (Stylized Dotted Painter)
          Positioned.fill(
            child: RepaintBoundary(
              child: Opacity(
                opacity: 0.1,
                child: CustomPaint(
                  painter: DottedWorldMapPainter(color: AppColors.primary),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 800.ms),

          // Content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                const Spacer(),

                // Connection Status & Timer
                Column(
                  children: [
                    Text(
                      "Secure connection",
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        color: Colors.white.withOpacity(0.4),
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2), // Mini gap
                    Consumer(
                      builder: (context, ref, child) {
                        final formattedTime = ref.watch(
                          vpnStateProvider.select((s) => s.formattedTime),
                        );
                        return AnimatedTimer(time: formattedTime);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                // Server Selection Pill
                Consumer(
                  builder: (context, ref, child) {
                    final isConnected = ref.watch(
                      vpnStateProvider.select((s) => s.isConnected),
                    );
                    final selectedCountry = ref.watch(
                      vpnStateProvider.select((s) => s.selectedCountry),
                    );
                    final selectedFlag = ref.watch(
                      vpnStateProvider.select((s) => s.selectedFlag),
                    );

                    return _buildServerPill(
                      context,
                      isConnected,
                      selectedCountry,
                      selectedFlag,
                    );
                  },
                ),

                const Spacer(flex: 2),

                // Power Button
                Consumer(
                  builder: (context, ref, child) {
                    final isConnected = ref.watch(
                      vpnStateProvider.select((s) => s.isConnected),
                    );
                    return PowerButton(
                      isConnected: isConnected,
                      onTap: () =>
                          ref.read(vpnStateProvider).toggleConnection(),
                    );
                  },
                ),

                const SizedBox(height: 8),

                Consumer(
                  builder: (context, ref, child) {
                    final isConnected = ref.watch(
                      vpnStateProvider.select((s) => s.isConnected),
                    );
                    return Text(
                      isConnected ? "CONNECTED" : "Tap to Connect",
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ).animate().fadeIn();
                  },
                ),

                const Spacer(),

                // Stats Cards
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Consumer(
                    builder: (context, ref, child) {
                      final downloadSpeed = ref.watch(
                        vpnStateProvider.select((s) => s.downloadSpeed),
                      );
                      final uploadSpeed = ref.watch(
                        vpnStateProvider.select((s) => s.uploadSpeed),
                      );

                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatCardV5(
                              "DOWNLOAD",
                              downloadSpeed.toStringAsFixed(1),
                              IconsaxPlusLinear.arrow_down_1,
                              AppColors.success,
                              downloadSpeed / 100,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildStatCardV5(
                              "UPLOAD",
                              uploadSpeed.toStringAsFixed(1),
                              IconsaxPlusLinear.arrow_up,
                              const Color(0xFFFFD700),
                              uploadSpeed / 100,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 0) {
            if (index == 0) return;
          }
          if (index == 1) {
            Navigator.pushReplacement(
              context,
              _noAnimRoute(const ServerSelectionPage()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              _noAnimRoute(const SpeedTestPage()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              _noAnimRoute(const PremiumPage()),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              _noAnimRoute(const ProfilePage()),
            );
          }
        },
      ),
    );
  }

  Route _noAnimRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
      child: Row(
        children: [
          _circleIcon(IconsaxPlusLinear.menu),
          const Spacer(),

          // Premium Button (Yellow) - Moved to the right
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700),
              borderRadius: BorderRadius.circular(24.r),
            ),
            child: Row(
              children: [
                Icon(
                  IconsaxPlusLinear.crown,
                  size: 16.sp,
                  color: Colors.black87,
                ),
                SizedBox(width: 6.w),
                Text(
                  "Premium",
                  style: GoogleFonts.inter(
                    color: Colors.black87,
                    fontWeight: FontWeight.w800,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          _circleIcon(IconsaxPlusLinear.speedometer),
        ],
      ),
    );
  }

  Widget _buildServerPill(
    BuildContext context,
    bool isConnected,
    String selectedCountry,
    String selectedFlag,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ServerSelectionPage()),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFF151B2C),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: CountryFlag.fromCountryCode(
                selectedFlag,
                width: 20.w,
                height: 20.w,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              selectedCountry,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              IconsaxPlusLinear.arrow_down,
              size: 16.sp,
              color: Colors.white54,
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleIcon(IconData icon) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF151B2C),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Icon(icon, size: 20.sp, color: Colors.white70),
    );
  }

  Widget _buildStatCardV5(
    String label,
    String value,
    IconData icon,
    Color color,
    double progress,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1524),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Colors.white.withOpacity(0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white38,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(icon, size: 14.sp, color: Colors.white38),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                "MB/s",
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: Colors.white38,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SegmentedProgressBar(progress: progress, color: color, segments: 12),
        ],
      ),
    );
  }
}

class DottedWorldMapPainter extends CustomPainter {
  final Color color;
  DottedWorldMapPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeCap = StrokeCap.round;

    final double spacing = 12.w;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Aesthetic tech-map pattern
        final double normalizedX = x / size.width;
        final double normalizedY = y / size.height;

        final bool isLand =
            (math.sin(normalizedX * 10) * math.cos(normalizedY * 8) > -0.2) &&
            (normalizedY > 0.1 && normalizedY < 0.85);

        if (isLand) {
          canvas.drawCircle(Offset(x, y), 1.w, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 0.5;

    for (double i = 0; i < size.width; i += 30.w) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 30.w) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
