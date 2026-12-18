import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Slim horizontal progress indicator using the brand primary color.
class AppLinearLoader extends StatelessWidget {
  /// Creates an [AppLinearLoader].
  const AppLinearLoader({
    this.value,
    this.minHeight = 3,
    this.semanticLabel,
    super.key,
  });

  /// Optional progress value between `0.0` and `1.0`; `null` for indeterminate.
  final double? value;

  /// Track thickness in dp (defaults to `3`).
  final double minHeight;

  /// Optional screen-reader label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return LinearProgressIndicator(
      value: value,
      minHeight: minHeight,
      semanticsLabel: semanticLabel,
      backgroundColor: colors.border,
      valueColor: AlwaysStoppedAnimation<Color>(colors.brandPrimary),
    );
  }
}
