import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'home_page.dart';
import 'server_selection_page.dart';
import 'speed_test_page.dart';
import 'premium_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 30.h),

                    // Profile Header
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 100.w,
                                height: 100.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  ),
                                  image: const DecorationImage(
                                    image: NetworkImage(
                                      "https://i.pravatar.cc/150?u=vpn_user",
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    IconsaxPlusLinear.camera,
                                    color: Colors.black,
                                    size: 16.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            "Alex Thompson",
                            style: GoogleFonts.inter(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              "PRO MEMBER",
                              style: GoogleFonts.inter(
                                color: AppColors.primary,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 40.h),

                    // Settings Section
                    _buildSettingsGroup("Account Settings", [
                      _buildSettingsTile(
                        IconsaxPlusLinear.user,
                        "Edit Profile",
                      ),
                      _buildSettingsTile(
                        IconsaxPlusLinear.notification,
                        "Notifications",
                      ),
                      _buildSettingsTile(
                        IconsaxPlusLinear.security_safe,
                        "Security & Privacy",
                      ),
                    ]),

                    SizedBox(height: 24.h),

                    _buildSettingsGroup("Subscription", [
                      _buildSettingsTile(
                        IconsaxPlusLinear.crown,
                        "My Plan",
                        trailing: "Premium",
                      ),
                      _buildSettingsTile(
                        IconsaxPlusLinear.receipt_2,
                        "Billing History",
                      ),
                    ]),

                    SizedBox(height: 24.h),

                    _buildSettingsGroup("Support", [
                      _buildSettingsTile(
                        IconsaxPlusLinear.info_circle,
                        "Help Center",
                      ),
                      _buildSettingsTile(
                        IconsaxPlusLinear.message_question,
                        "Submit a Ticket",
                      ),
                    ]),

                    SizedBox(height: 30.h),

                    // Logout
                    TextButton(
                      onPressed: () {},
                      child: Text(
                        "Logout Account",
                        style: GoogleFonts.inter(
                          color: AppColors.error,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 4,
        onTap: (index) {
          if (index == 4) return; // Already on Profile
          if (index == 0) {
            Navigator.pushReplacement(context, _noAnimRoute(const HomePage()));
          } else if (index == 1) {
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
            "My Profile",
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          _circleAction(IconsaxPlusLinear.setting_2, () {}),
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

  Widget _buildSettingsGroup(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
          child: Text(
            title,
            style: GoogleFonts.inter(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Column(children: tiles),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, {String? trailing}) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: Colors.white, size: 18.sp),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing != null
          ? Text(
              trailing,
              style: GoogleFonts.inter(
                color: AppColors.primary,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            )
          : Icon(
              IconsaxPlusLinear.arrow_right_3,
              color: Colors.white24,
              size: 16.sp,
            ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      onTap: () {},
    );
  }
}
