import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Arrangement of the primary Bikram Sambat date and secondary AD date.
enum DualDateLayout {
  /// Places AD beside BS and wraps automatically on narrow screens.
  inline,

  /// Always places the AD date beneath the BS date.
  stacked,
}

/// Displays a pre-formatted Bikram Sambat date prominently alongside its
/// secondary AD date without performing any calendar conversion.
class DualDateText extends StatelessWidget {
  /// Creates a [DualDateText].
  const DualDateText({
    required this.bsDate,
    this.adDate,
    this.layout = DualDateLayout.inline,
    super.key,
  });

  /// Primary Bikram Sambat formatted date string.
  final String bsDate;

  /// Optional secondary AD formatted date string.
  final String? adDate;

  /// Inline (auto-wrapping) or stacked layout.
  final DualDateLayout layout;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final bsStyle = AppTextStyles.tabular(
      (textTheme.bodyMedium ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w500,
        color: colors.textPrimary,
      ),
    );
    final adStyle = AppTextStyles.tabular(
      (textTheme.bodySmall ?? const TextStyle()).copyWith(
        fontWeight: FontWeight.w400,
        color: colors.textSecondaryDate,
      ),
    );

    final hasAd = adDate != null && adDate!.isNotEmpty;
    if (!hasAd) {
      return Text(bsDate, style: bsStyle);
    }

    if (layout == DualDateLayout.stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(bsDate, style: bsStyle),
          const SizedBox(height: 2),
          Text(adDate!, style: adStyle),
        ],
      );
    }

    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(bsDate, style: bsStyle),
        Text(adDate!, style: adStyle),
      ],
    );
  }
}
