import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Slim horizontal progress indicator using the brand primary color by default.
class AppLinearLoader extends StatelessWidget {
  /// Creates an [AppLinearLoader].
  const AppLinearLoader({
    this.value,
    this.minHeight = 3,
    this.color,
    this.backgroundColor,
    this.borderRadius,
    this.semanticLabel,
    super.key,
  });

  /// Optional progress value between `0.0` and `1.0`; `null` for indeterminate.
  final double? value;

  /// Track thickness in dp (defaults to `3`).
  final double minHeight;

  /// Optional foreground indicator color override (defaults to `brandPrimary`).
  final Color? color;

  /// Optional track background color override (defaults to `border`).
  final Color? backgroundColor;

  /// Optional corner radius applied to both the track and indicator bar.
  final BorderRadiusGeometry? borderRadius;

  /// Optional screen-reader label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return LinearProgressIndicator(
      value: value,
      minHeight: minHeight,
      borderRadius: borderRadius ?? BorderRadius.zero,
      semanticsLabel: semanticLabel,
      backgroundColor: backgroundColor ?? colors.border,
      valueColor: AlwaysStoppedAnimation<Color>(color ?? colors.brandPrimary),
    );
  }
}
