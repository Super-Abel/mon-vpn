import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gap/gap.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/server_list_tile.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../../domain/entities/vpn_server.dart';
import '../providers/vpn_provider.dart';
import 'home_page.dart';
import 'speed_test_page.dart';
import 'premium_page.dart';
import 'profile_page.dart';

class ServerSelectionPage extends ConsumerStatefulWidget {
  const ServerSelectionPage({super.key});

  @override
  ConsumerState<ServerSelectionPage> createState() =>
      _ServerSelectionPageState();
}

class _ServerSelectionPageState extends ConsumerState<ServerSelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isRecommendedOnly = false;
  bool _isAutoSelect = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {});
  }

  List<VpnServer> _getFilteredServers(List<VpnServer> allServers) {
    return allServers.where((s) {
      final matchesSearch = s.country.toLowerCase().contains(
        _searchController.text.toLowerCase(),
      );
      final matchesTab = !_isRecommendedOnly || s.isRecommended;
      return matchesSearch && matchesTab;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(IconsaxPlusLinear.arrow_left_1),
          onPressed: () => Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => const HomePage(),
              transitionDuration: Duration.zero,
            ),
          ),
        ),
        title: Text(
          "Select server",
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                // Search Bar
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      icon: Icon(
                        IconsaxPlusLinear.search_normal_1,
                        color: AppColors.textSecondary,
                        size: 18.sp,
                      ),
                      hintText: "Search",
                      hintStyle: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 14.sp,
                      ),
                      border: InputBorder.none,
                      suffixIcon: Icon(
                        IconsaxPlusLinear.microphone_2,
                        color: AppColors.textSecondary,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Tabs
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isRecommendedOnly = true);
                          _onSearchChanged();
                        },
                        child: _buildTab("Recommended", _isRecommendedOnly),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isRecommendedOnly = false);
                          _onSearchChanged();
                        },
                        child: _buildTab("Global", !_isRecommendedOnly),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Auto Selection
                Row(
                  children: [
                    Icon(
                      IconsaxPlusLinear.refresh_2,
                      color: AppColors.textSecondary,
                      size: 18.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      "Auto Selection",
                      style: GoogleFonts.inter(
                        color: AppColors.textPrimary,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _isAutoSelect,
                      onChanged: (v) => setState(() => _isAutoSelect = v),
                      activeColor: AppColors.primary,
                      activeTrackColor: AppColors.primary.withOpacity(0.2),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Select server",
                    style: GoogleFonts.inter(
                      color: AppColors.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
                Gap(16.h),
              ],
            ),
          ),

          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final allServers = ref.watch(
                  vpnStateProvider.select((s) => s.servers),
                );
                final filtered = _getFilteredServers(allServers);

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      "No servers found",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14.sp,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final server = filtered[index];
                    return ServerListTile(
                          server: server,
                          onTap: () {
                            ref
                                .read(vpnStateProvider)
                                .connect(server.country, server.flagCode);
                            Navigator.pop(context);
                          },
                        )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
                        .slideX(begin: 0.2, end: 0);
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 1) return; // Already on Server Selection
          if (index == 0) {
            Navigator.pushReplacement(context, _noAnimRoute(const HomePage()));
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

  Widget _buildTab(String label, bool active) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        color: active ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: active ? AppColors.borderSubtle : Colors.transparent,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: active ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            fontSize: 13.sp,
          ),
        ),
      ),
    );
  }
}
