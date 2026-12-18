import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Full-row tappable checkbox tile with 18 px rounded indicator and optional
/// subtitle and validation error text.
class AppCheckboxTile extends StatelessWidget {
  /// Creates an [AppCheckboxTile].
  const AppCheckboxTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  /// Primary localized label.
  final String title;

  /// Optional supporting description beneath [title].
  final String? subtitle;

  /// Current checked state.
  final bool value;

  /// Called with the toggled boolean when tapped.
  final ValueChanged<bool>? onChanged;

  /// Optional clinical error message displayed below the row.
  final String? errorText;

  /// Enables interaction when true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final canTap = enabled && onChanged != null;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          checked: value,
          enabled: canTap,
          label: title,
          child: Material(
            color: colors.surface.withValues(alpha: 0.0),
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            child: InkWell(
              onTap: canTap ? () => onChanged!(!value) : null,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: value,
                            onChanged: canTap
                                ? (next) => onChanged!(next ?? false)
                                : null,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              title,
                              style: (textTheme.bodyMedium ?? const TextStyle())
                                  .copyWith(
                                    color: canTap
                                        ? colors.textPrimary
                                        : colors.textSubtle,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            if (subtitle != null) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style:
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(
                                          color: canTap
                                              ? colors.textSecondary
                                              : colors.textSubtle,
                                        ),
                              ),
                            ],
                          ],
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
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.s4),
            child: Text(
              errorText!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
