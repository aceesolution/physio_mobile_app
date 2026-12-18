import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import 'skeleton_box.dart';

/// Single-line text shimmer placeholder built on [SkeletonBox].
class SkeletonLine extends StatelessWidget {
  /// Creates a [SkeletonLine].
  const SkeletonLine({
    this.width,
    this.widthFactor,
    this.height = 14,
    this.borderRadius = AppSpacing.radiusBadge,
    super.key,
  });

  /// Explicit width in dp; ignored if [widthFactor] is provided.
  final double? width;

  /// Fractional width (`0.0..1.0`) relative to parent constraints.
  final double? widthFactor;

  /// Line height in dp (defaults to `14`).
  final double height;

  /// Corner radius (defaults to `6`).
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final box = SkeletonBox(
      width: widthFactor != null ? double.infinity : width,
      height: height,
      borderRadius: borderRadius,
    );

    if (widthFactor == null) return box;
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: widthFactor!.clamp(0.05, 1.0),
        child: box,
      ),
    );
  }
}
