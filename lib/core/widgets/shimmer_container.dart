import 'package:flutter/material.dart';
import 'package:shababi_admin/core/utils/constats.dart';
import 'package:shimmer/shimmer.dart';

import '../utils/colors.dart';

class ShimmerContainer extends StatelessWidget {
  const ShimmerContainer({
    super.key,
    this.width,
    this.height,
    this.circularRadius,
    this.margin,
  });
  final double? width;
  final double? height;
  final double? circularRadius;
  final EdgeInsetsGeometry? margin;
  @override
  Widget build(BuildContext context) {
    return ShimmerWidget(
      margin: margin,
      width: width,
      height: height,
      radius: kBorderRadius,
    );
  }
}

class ShimmerWidget extends StatelessWidget {
  const ShimmerWidget({
    super.key,
    required this.margin,
    required this.width,
    required this.height,
    required this.radius,
  });

  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.baseShimmerColor,
      highlightColor: AppColors.highLightShimmerColor,
      child: Container(
        margin: margin,
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.baseShimmerColor,
          borderRadius: BorderRadius.circular(radius!),
        ),
      ),
    );
  }
}
