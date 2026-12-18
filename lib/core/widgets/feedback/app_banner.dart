import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Inline clinical notice banner using fixed [StatusTone] colors with optional
/// action button and dismiss control.
class AppBanner extends StatelessWidget {
  /// Creates an [AppBanner].
  const AppBanner({
    required this.title,
    this.message,
    this.tone = StatusTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip,
    super.key,
  });

  /// Preset banner for offline connectivity notices.
  const AppBanner.offline({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip,
    super.key,
  }) : tone = StatusTone.warning,
       icon = Icons.wifi_off_rounded;

  /// Preset banner for read-only / locked clinical mode notices.
  const AppBanner.readOnly({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip,
    super.key,
  }) : tone = StatusTone.neutral,
       icon = Icons.lock_outline_rounded;

  /// Preset banner for clinic subscription/trial notices.
  const AppBanner.trialNotice({
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.dismissTooltip,
    this.tone = StatusTone.info,
    super.key,
  }) : icon = Icons.campaign_outlined;

  /// Primary localized banner heading.
  final String title;

  /// Optional supporting body message.
  final String? message;

  /// Fixed clinical tone (`info`, `success`, `warning`, `danger`, `neutral`).
  final StatusTone tone;

  /// Optional leading icon; defaults to an icon matching [tone].
  final IconData? icon;

  /// Optional localized inline action button label.
  final String? actionLabel;

  /// Callback invoked when [actionLabel] is tapped.
  final VoidCallback? onAction;

  /// Optional dismiss callback; shows a close icon button when non-null.
  final VoidCallback? onDismiss;

  /// Localized tooltip for the dismiss button.
  final String? dismissTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;
    final resolvedIcon = icon ?? _defaultIcon(tone);

    return Semantics(
      container: true,
      label: title,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          color: toneColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(color: toneColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    resolvedIcon,
                    size: AppSpacing.iconMd,
                    color: toneColors.text,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: (textTheme.labelLarge ?? const TextStyle())
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (message != null && message!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          message!,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                if (onDismiss != null)
                  IconButton(
                    onPressed: onDismiss,
                    tooltip: dismissTooltip,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTouchTarget,
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppSpacing.iconMd,
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s8),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _defaultIcon(StatusTone tone) {
    return switch (tone) {
      StatusTone.success => Icons.check_circle_outline_rounded,
      StatusTone.warning => Icons.warning_amber_rounded,
      StatusTone.danger => Icons.error_outline_rounded,
      StatusTone.info => Icons.info_outline_rounded,
      StatusTone.neutral => Icons.info_outline_rounded,
    };
  }
}
