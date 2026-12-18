import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Patient-style list row with leading slot, title, optional subtitle,
/// wrapping metadata chips, trailing widget, and a minimum 64 dp height.
class AppListTile extends StatelessWidget {
  /// Creates an [AppListTile].
  const AppListTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.chips = const <Widget>[],
    this.selected = false,
    this.enabled = true,
    this.onTap,
    this.padding,
    super.key,
  });

  /// Primary row title.
  final String title;

  /// Optional supporting subtitle beneath [title].
  final String? subtitle;

  /// Optional leading widget (e.g. [AppAvatar] or status icon).
  final Widget? leading;

  /// Optional trailing action or summary widget.
  final Widget? trailing;

  /// Optional badges or metadata chips wrapped beneath [subtitle].
  final List<Widget> chips;

  /// Highlights the row with a 10% brand tint and brand border when true.
  final bool selected;

  /// Enables tap interaction and primary text contrast when true.
  final bool enabled;

  /// Tap callback.
  final VoidCallback? onTap;

  /// Optional inner padding override.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final canTap = enabled && onTap != null;

    final background = !enabled
        ? colors.hoverSecondary
        : (selected ? colors.brandSelectedTint : colors.surface);
    final borderColor = selected && enabled
        ? colors.brandPrimary
        : colors.border;

    return Semantics(
      button: canTap,
      selected: selected,
      enabled: enabled,
      label: title,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: InkWell(
          onTap: canTap ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.listTileMinHeight,
            ),
            padding:
                padding ??
                const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(
                color: borderColor,
                width: selected && enabled ? 1.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(width: AppSpacing.s12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.titleMedium ?? const TextStyle())
                            .copyWith(
                              color: enabled
                                  ? colors.textPrimary
                                  : colors.textSubtle,
                            ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                color: enabled
                                    ? colors.textSecondary
                                    : colors.textSubtle,
                              ),
                        ),
                      ],
                      if (chips.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s8),
                        Wrap(
                          spacing: AppSpacing.s4,
                          runSpacing: AppSpacing.s4,
                          children: chips,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.s12),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
