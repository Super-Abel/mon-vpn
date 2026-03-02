import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:country_flags/country_flags.dart';
import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/stat_chip.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../providers/vpn_provider.dart';
import 'home_page.dart';
import 'server_selection_page.dart';
import 'premium_page.dart';
import 'profile_page.dart';

class SpeedTestPage extends ConsumerStatefulWidget {
  const SpeedTestPage({super.key});

  @override
  ConsumerState<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends ConsumerState<SpeedTestPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _speedController;
  late Animation<double> _speedAnimation;

  @override
  void initState() {
    super.initState();
    _speedController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _speedAnimation = Tween<double>(begin: 0.0, end: 0.205).animate(
      CurvedAnimation(parent: _speedController, curve: Curves.elasticOut),
    );

    _speedController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _speedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No top-level watch of vpnStateProvider to avoid full-page rebuilds.
    // Rebuilds are localized using Consumers.

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -100.h,
            left: 0,
            right: 0,
            child: Container(
              height: 400.h,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    Colors.transparent,
                  ],
                  radius: 1.2,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),

                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox.shrink(),
                        // Top Stat Chips
                        Consumer(
                          builder: (context, ref, child) {
                            final pingMs = ref.watch(
                              vpnStateProvider.select((s) => s.pingMs),
                            );
                            final selectedFlag = ref.watch(
                              vpnStateProvider.select((s) => s.selectedFlag),
                            );
                            final selectedCountry = ref.watch(
                              vpnStateProvider.select((s) => s.selectedCountry),
                            );

                            return Row(
                              children: [
                                Expanded(
                                  child: StatChip(
                                    icon: Icons.signal_cellular_alt,
                                    label: "Ping-${pingMs.toInt()}ms",
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: StatChip(
                                    leading: ClipOval(
                                      child: CountryFlag.fromCountryCode(
                                        selectedFlag,
                                        width: 18.w,
                                        height: 18.w,
                                      ),
                                    ),
                                    label: selectedCountry,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                const Expanded(
                                  child: StatChip(
                                    icon: IconsaxPlusLinear.wifi,
                                    label: "Jitter-165ms",
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        // The Gauge
                        Consumer(
                          builder: (context, ref, child) {
                            final isConnected = ref.watch(
                              vpnStateProvider.select((s) => s.isConnected),
                            );
                            final downloadSpeed = ref.watch(
                              vpnStateProvider.select((s) => s.downloadSpeed),
                            );
                            final uploadSpeed = ref.watch(
                              vpnStateProvider.select((s) => s.uploadSpeed),
                            );

                            return _buildGauge(
                              isConnected,
                              downloadSpeed,
                              uploadSpeed,
                            );
                          },
                        ),

                        // Bottom Stats Row
                        Consumer(
                          builder: (context, ref, child) {
                            final downloadSpeed = ref.watch(
                              vpnStateProvider.select((s) => s.downloadSpeed),
                            );
                            final uploadSpeed = ref.watch(
                              vpnStateProvider.select((s) => s.uploadSpeed),
                            );
                            final pingMs = ref.watch(
                              vpnStateProvider.select((s) => s.pingMs),
                            );

                            return Row(
                              children: [
                                Expanded(
                                  child: _buildFinalStatCard(
                                    "Download",
                                    downloadSpeed.toStringAsFixed(1),
                                    "Mbps",
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: _buildFinalStatCard(
                                    "Ping",
                                    pingMs.toInt().toString(),
                                    "Mbps",
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: _buildFinalStatCard(
                                    "Upload",
                                    uploadSpeed.toStringAsFixed(1),
                                    "Mbps",
                                    isUpload: true,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        // Action Button
                        _buildRequestButton(),
                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 2) return; // Already on Speed Test (Shield)
          if (index == 0) {
            Navigator.pushReplacement(context, _noAnimRoute(const HomePage()));
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              _noAnimRoute(const ServerSelectionPage()),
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

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleAction(
            IconsaxPlusLinear.arrow_left_1,
            () => Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const HomePage(),
                transitionDuration: Duration.zero,
              ),
            ),
          ),
          Text(
            "Speed Test",
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          _circleAction(IconsaxPlusLinear.info_circle, () {}),
        ],
      ),
    );
  }

  Widget _circleAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: const Color(0xFF151B2C),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Icon(icon, color: Colors.white, size: 20.sp),
      ),
    );
  }

  Widget _buildGauge(
    bool isConnected,
    double downloadSpeed,
    double uploadSpeed,
  ) {
    return SizedBox(
      width: 320.w,
      height: 320.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow for gauge
          Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.12),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),

          // Scale Numbers & Ticks
          CustomPaint(
            size: Size(320.w, 320.w),
            painter: SpeedometerPainter(
              value: isConnected
                  ? (downloadSpeed / 100)
                  : _speedAnimation.value,
            ),
          ),

          // Inner Circle Display
          Container(
            width: 170.w,
            height: 170.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF1E2D4A).withOpacity(0.8),
                  const Color(0xFF0F1524),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 30,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Uploading",
                  style: GoogleFonts.inter(
                    color: Colors.white54,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                AnimatedBuilder(
                  animation: _speedAnimation,
                  builder: (context, child) {
                    final speed = uploadSpeed > 0
                        ? uploadSpeed
                        : (_speedAnimation.value * 100);
                    return Text(
                      speed.toStringAsFixed(1),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 44.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    );
                  },
                ),
                Text(
                  "Mbps",
                  style: GoogleFonts.inter(
                    color: Colors.white38,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinalStatCard(
    String label,
    String value,
    String unit, {
    bool isUpload = false,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1524).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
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
                  color: Colors.white54,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isUpload)
                Icon(
                  IconsaxPlusLinear.arrow_up,
                  color: Colors.white54,
                  size: 14.sp,
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 4.w),
              Text(
                unit,
                style: GoogleFonts.inter(
                  fontSize: 10.sp,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestButton() {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          colors: [const Color(0xFF1E2D4A), const Color(0xFF0F1524)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(16.r),
          child: Center(
            child: Text(
              "Request Connection",
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SpeedometerPainter extends CustomPainter {
  final double value; // 0.0 to 1.0

  static const double startAngle = 140 * math.pi / 180;
  static const double sweepAngle = 260 * math.pi / 180;

  SpeedometerPainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // 1. Background Gray Ticks (Small ones)
    final tickPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 1.2.w
      ..strokeCap = StrokeCap.round;

    const int totalTicks = 60;
    for (int i = 0; i <= totalTicks; i++) {
      final angle = startAngle + (sweepAngle * (i / totalTicks));
      final innerRadius = radius - 12.w;
      final outerRadius = radius - 2.w;

      canvas.drawLine(
        Offset(
          center.dx + innerRadius * math.cos(angle),
          center.dy + innerRadius * math.sin(angle),
        ),
        Offset(
          center.dx + outerRadius * math.cos(angle),
          center.dy + outerRadius * math.sin(angle),
        ),
        tickPaint,
      );
    }

    // 2. Main Labels (Matching design positions)
    final List<Map<String, dynamic>> graduations = [
      {'val': 0.0, 'label': '20'},
      {'val': 0.15, 'label': '50'},
      {'val': 0.3, 'label': '100'},
      {'val': 0.5, 'label': '200'},
      {'val': 0.7, 'label': '300'},
      {'val': 0.85, 'label': '500'},
      {'val': 0.95, 'label': '750'},
      {'val': 1.0, 'label': '1g'},
    ];

    for (var grad in graduations) {
      final angle = startAngle + (sweepAngle * grad['val']);
      final labelRadius = radius + 30.w;
      final labelPos = Offset(
        center.dx + labelRadius * math.cos(angle),
        center.dy + labelRadius * math.sin(angle),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: grad['label'],
          style: GoogleFonts.inter(
            color: Colors.white24,
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, labelPos - Offset(tp.width / 2, tp.height / 2));
    }

    // 3. Glowing Progress Arc (Thin line like in image)
    final progressPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.5.w
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Outer Glow for arc
    final glowPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.4)
      ..strokeWidth = 6.w
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final double activeSweep = sweepAngle * value;

    if (activeSweep > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 2.w),
        startAngle,
        activeSweep,
        false,
        glowPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius + 2.w),
        startAngle,
        activeSweep,
        false,
        progressPaint,
      );

      // End dot for progress
      final endAngle = startAngle + activeSweep;
      final dotPos = Offset(
        center.dx + (radius + 2.w) * math.cos(endAngle),
        center.dy + (radius + 2.w) * math.sin(endAngle),
      );
      canvas.drawCircle(dotPos, 4.w, Paint()..color = AppColors.primary);
      canvas.drawCircle(
        dotPos,
        8.w,
        Paint()
          ..color = AppColors.primary.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant SpeedometerPainter oldDelegate) =>
      oldDelegate.value != value;
}
