import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';

class CategorySkeleton extends StatelessWidget {
  const CategorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceElevated,
      highlightColor: AppColors.surface,
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: 66,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
      ),
    );
  }
}
