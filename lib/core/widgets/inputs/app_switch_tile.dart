import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Full-row tappable boolean switch tile with title and optional subtitle.
class AppSwitchTile extends StatelessWidget {
  /// Creates an [AppSwitchTile].
  const AppSwitchTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.enabled = true,
    super.key,
  });

  /// Primary localized label.
  final String title;

  /// Optional supporting description beneath [title].
  final String? subtitle;

  /// Current switch state.
  final bool value;

  /// Called with the toggled boolean when tapped.
  final ValueChanged<bool>? onChanged;

  /// Enables interaction when true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final canTap = enabled && onChanged != null;

    return Semantics(
      toggled: value,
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
                children: <Widget>[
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
                            style: (textTheme.bodySmall ?? const TextStyle())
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
                  const SizedBox(width: AppSpacing.s12),
                  Switch(value: value, onChanged: canTap ? onChanged : null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
