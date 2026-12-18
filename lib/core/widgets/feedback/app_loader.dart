import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Centered circular loading indicator with optional localized caption.
class AppLoader extends StatelessWidget {
  /// Creates an [AppLoader].
  const AppLoader({
    this.size = 28,
    this.strokeWidth = 2.5,
    this.message,
    this.color,
    super.key,
  });

  /// Diameter of the progress indicator.
  final double size;

  /// Stroke thickness of the spinner ring.
  final double strokeWidth;

  /// Optional localized caption rendered beneath the spinner.
  final String? message;

  /// Optional color override; defaults to `colors.brandPrimary`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Semantics(
        label: message,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: size,
              child: CircularProgressIndicator(
                strokeWidth: strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(
                  color ?? colors.brandPrimary,
                ),
              ),
            ),
            if (message != null && message!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.s12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
