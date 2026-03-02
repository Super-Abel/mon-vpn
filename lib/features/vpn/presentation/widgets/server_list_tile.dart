import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:country_flags/country_flags.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/vpn_server.dart';
import '../providers/vpn_provider.dart';

class ServerListTile extends ConsumerWidget {
  final VpnServer server;
  final VoidCallback onTap;

  const ServerListTile({super.key, required this.server, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isActuallyConnected = ref.watch(
      vpnStateProvider.select(
        (s) => s.isConnected && s.selectedCountry == server.country,
      ),
    );

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isActuallyConnected
            ? const Color(0xFF1E2D4A)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isActuallyConnected
              ? AppColors.primary.withOpacity(0.4)
              : Colors.white.withOpacity(0.06),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          // Flag
          SizedBox(
            width: 48.w,
            height: 48.w,
            child: Stack(
              children: [
                ClipOval(
                  child: CountryFlag.fromCountryCode(
                    server.flagCode,
                    width: 48.w,
                    height: 48.w,
                  ),
                ),
                if (isActuallyConnected)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        IconsaxPlusBold.tick_circle,
                        color: Colors.white,
                        size: 10.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),

          // Country info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  server.country,
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${server.locationCount} Location',
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.signal_cellular_alt,
                      color: server.latency < 100
                          ? AppColors.success
                          : (server.latency < 250
                                ? Colors.orangeAccent
                                : AppColors.error),
                      size: 14.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${server.latency}ms',
                      style: GoogleFonts.inter(
                        color: AppColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action Button
          GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isActuallyConnected
                    ? AppColors.error
                    : const Color(0xFF262C3D),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                isActuallyConnected ? 'Disconnect' : 'Connect',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
