import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Discrete integer slider (`0..max` by default) with a value bubble and
/// min/max labels, suited for pain scores and ROM scales.
class AppSliderField extends StatelessWidget {
  /// Creates an [AppSliderField].
  const AppSliderField({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 10,
    this.label,
    this.minLabel,
    this.maxLabel,
    this.valueFormatter,
    this.enabled = true,
    super.key,
  }) : assert(max > min, 'max must be greater than min');

  /// Current discrete integer value clamped between [min] and [max].
  final int value;

  /// Called with the updated integer value.
  final ValueChanged<int>? onChanged;

  /// Minimum integer value (defaults to `0`).
  final int min;

  /// Maximum integer value (defaults to `10`).
  final int max;

  /// Optional label displayed above the slider.
  final String? label;

  /// Optional caption displayed at the left end beneath the track.
  final String? minLabel;

  /// Optional caption displayed at the right end beneath the track.
  final String? maxLabel;

  /// Optional formatter for the value bubble (defaults to `$value`).
  final String Function(int value)? valueFormatter;

  /// Enables dragging and tapping when true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final clamped = value.clamp(min, max);
    final bubbleText = valueFormatter?.call(clamped) ?? '$clamped';
    final canEdit = enabled && onChanged != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (label != null)
              Expanded(
                child: Text(
                  label!,
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: canEdit ? colors.textPrimary : colors.textSubtle,
                  ),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: AppSpacing.s8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: canEdit
                    ? colors.brandPrimarySoft
                    : colors.hoverSecondary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(
                  color: canEdit ? colors.brandPrimary : colors.border,
                ),
              ),
              child: Text(
                bubbleText,
                style: AppTextStyles.tabular(
                  (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: canEdit ? colors.brandPrimary : colors.textSubtle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: canEdit ? colors.brandPrimary : colors.border,
            inactiveTrackColor: colors.border,
            thumbColor: canEdit ? colors.brandPrimary : colors.textSubtle,
            overlayColor: colors.brandFocusRing,
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            valueIndicatorColor: colors.textPrimary,
            valueIndicatorTextStyle:
                (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  color: colors.surface,
                ),
          ),
          child: Slider(
            value: clamped.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: bubbleText,
            onChanged: canEdit ? (next) => onChanged!(next.round()) : null,
          ),
        ),
        if (minLabel != null || maxLabel != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Text(
                    minLabel ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: Text(
                    maxLabel ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
