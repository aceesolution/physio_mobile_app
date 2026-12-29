import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/more_view_models.dart';

/// Titled card grouping related [MoreMenuItem] navigation rows with dividers.
class MoreMenuGroupCard extends StatelessWidget {
  /// Creates a [MoreMenuGroupCard].
  const MoreMenuGroupCard({required this.group, this.onItemTap, super.key});

  /// Section title and menu items rendered inside this card.
  final MoreMenuGroup group;

  /// Called with the tapped [MoreMenuItem].
  final ValueChanged<MoreMenuItem>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (group.items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.s4,
            bottom: AppSpacing.s8,
          ),
          child: Text(
            group.title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(group.items.length, (index) {
              final item = group.items[index];
              final isLast = index == group.items.length - 1;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _MenuRow(
                    item: item,
                    onTap: item.enabled && onItemTap != null
                        ? () => onItemTap!(item)
                        : null,
                  ),
                  if (!isLast) const AppDivider(),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.item, this.onTap});

  final MoreMenuItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final Color iconBg = !item.enabled
        ? colors.hoverSecondary
        : (item.isDestructive ? colors.danger.fill : colors.info.fill);
    final Color iconFg = !item.enabled
        ? colors.textSubtle
        : (item.isDestructive ? colors.danger.text : colors.info.text);
    final Color labelColor = !item.enabled
        ? colors.textSubtle
        : (item.isDestructive ? colors.danger.text : colors.textPrimary);

    return Semantics(
      button: true,
      enabled: item.enabled,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.icon,
                    size: AppSpacing.iconMd,
                    color: iconFg,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.titleMedium ?? const TextStyle())
                            .copyWith(color: labelColor),
                      ),
                      if (item.subtitle != null &&
                          item.subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                color: item.enabled
                                    ? colors.textSecondary
                                    : colors.textSubtle,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.badgeCount > 0) ...<Widget>[
                  const SizedBox(width: AppSpacing.s8),
                  AppBadge(count: item.badgeCount),
                ],
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppSpacing.iconMd,
                  color: item.enabled ? colors.textSubtle : colors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
