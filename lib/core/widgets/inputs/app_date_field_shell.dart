import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Read-only tap-to-open date field shell displaying a pre-formatted date
/// string (e.g. Bikram Sambat primary + AD secondary) without embedding any
/// calendar implementation.
class AppDateFieldShell extends StatelessWidget {
  /// Creates an [AppDateFieldShell].
  const AppDateFieldShell({
    required this.onTap,
    this.valueText,
    this.secondaryText,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.clearTooltip,
    this.onClear,
    this.isRequired = false,
    this.enabled = true,
    this.leadingIcon = Icons.calendar_today_outlined,
    super.key,
  });

  /// Pre-formatted primary date text (e.g. Bikram Sambat string).
  final String? valueText;

  /// Optional secondary date text (e.g. AD date string).
  final String? secondaryText;

  /// Static label above the field.
  final String? label;

  /// Placeholder text displayed when [valueText] is null or empty.
  final String? hintText;

  /// Supporting text beneath the field.
  final String? helperText;

  /// External clinical error message.
  final String? errorText;

  /// Tooltip for the optional clear button.
  final String? clearTooltip;

  /// Called when the user taps the clear icon; omit to hide the button.
  final VoidCallback? onClear;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables tapping when true.
  final bool enabled;

  /// Leading calendar icon.
  final IconData leadingIcon;

  /// Invoked when the field surface is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasValue = valueText != null && valueText!.isNotEmpty;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: enabled ? colors.textPrimary : colors.textSubtle,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text.rich(
            TextSpan(
              text: label,
              style: labelStyle,
              children: isRequired
                  ? <InlineSpan>[
                      TextSpan(
                        text: ' *',
                        style: labelStyle.copyWith(color: colors.danger.text),
                      ),
                    ]
                  : const <InlineSpan>[],
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        Semantics(
          button: true,
          enabled: enabled,
          label: label ?? hintText,
          value: valueText,
          child: Material(
            color: enabled ? colors.surface : colors.hoverSecondary,
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            child: InkWell(
              onTap: enabled ? onTap : null,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.inputHeight,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    border: Border.all(
                      color: hasError
                          ? colors.danger.text
                          : (enabled ? colors.inputBorder : colors.border),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        leadingIcon,
                        size: AppSpacing.iconMd,
                        color: enabled
                            ? colors.textSecondary
                            : colors.textSubtle,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: hasValue
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    valueText!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.tabular(
                                      (textTheme.bodyLarge ?? const TextStyle())
                                          .copyWith(
                                            fontSize: 16,
                                            color: enabled
                                                ? colors.textPrimary
                                                : colors.textSubtle,
                                          ),
                                    ),
                                  ),
                                  if (secondaryText != null &&
                                      secondaryText!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Text(
                                      secondaryText!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.tabular(
                                        (textTheme.bodySmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textSecondaryDate,
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : Text(
                                hintText ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (textTheme.bodyLarge ?? const TextStyle())
                                        .copyWith(
                                          fontSize: 16,
                                          color: colors.textSubtle,
                                        ),
                              ),
                      ),
                      if (hasValue && onClear != null && enabled)
                        IconButton(
                          onPressed: onClear,
                          tooltip: clearTooltip,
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
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(
            errorText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.danger.text,
            ),
          ),
        ] else if (helperText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(
            helperText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
