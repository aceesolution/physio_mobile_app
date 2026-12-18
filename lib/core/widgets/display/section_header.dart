import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Section header with title, optional subtitle, and optional trailing action.
class SectionHeader extends StatelessWidget {
  /// Creates a [SectionHeader].
  const SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.trailing,
    super.key,
  });

  /// Primary section title.
  final String title;

  /// Optional supporting subtitle beneath [title].
  final String? subtitle;

  /// Optional localized text link label on the right.
  final String? actionLabel;

  /// Callback invoked when [actionLabel] is tapped.
  final VoidCallback? onAction;

  /// Optional custom trailing widget replacing [actionLabel].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    Widget? effectiveTrailing = trailing;
    if (effectiveTrailing == null && actionLabel != null && onAction != null) {
      effectiveTrailing = TextButton(
        onPressed: onAction,
        style: TextButton.styleFrom(
          foregroundColor: colors.brandPrimary,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        ),
        child: Text(actionLabel!, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (effectiveTrailing != null) ...<Widget>[
          const SizedBox(width: AppSpacing.s8),
          effectiveTrailing,
        ],
      ],
    );
  }
}
