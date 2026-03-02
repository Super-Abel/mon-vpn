import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SegmentedProgressBar extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final Color color;
  final int segments;

  const SegmentedProgressBar({
    super.key,
    required this.progress,
    required this.color,
    this.segments = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(segments, (index) {
        final segmentThreshold = (index + 1) / segments;
        final isActive = progress >= segmentThreshold;

        return Expanded(
          child: Container(
            height: 6.h,
            margin: EdgeInsets.symmetric(horizontal: 1.w),
            decoration: BoxDecoration(
              color: isActive ? color : Colors.white,
              borderRadius: BorderRadius.circular(2.r),
              border: Border.all(color: Colors.black, width: 0.5),
            ),
          ),
        );
      }),
    );
  }
}
