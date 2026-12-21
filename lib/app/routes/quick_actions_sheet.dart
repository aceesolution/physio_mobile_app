import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Action descriptor rendered as a tile in [QuickActionsSheet].
@immutable
class QuickActionItem {
  /// Creates a [QuickActionItem].
  const QuickActionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isPrimary = false,
    this.tone = StatusTone.info,
    this.enabled = true,
  });

  /// Unique identifier returned when this card is tapped.
  final String id;

  /// Localized action title (e.g. `"New Patient"`).
  final String title;

  /// Localized supporting caption (e.g. `"Intake & Register"`).
  final String subtitle;

  /// Leading icon displayed inside the rounded badge.
  final IconData icon;

  /// Renders the icon badge with solid brand primary fill when true.
  final bool isPrimary;

  /// Fixed clinical tone used for the icon badge when [isPrimary] is false.
  final StatusTone tone;

  /// Disables tapping and dims the card when false.
  final bool enabled;
}

/// Modal bottom sheet displaying a 2-column grid of clinic quick actions
/// launched from the centered `+` button in [NavBarHost].
class QuickActionsSheet extends StatelessWidget {
  /// Creates a [QuickActionsSheet].
  const QuickActionsSheet({
    required this.actions,
    this.emptyTitle,
    this.emptyMessage,
    super.key,
  });

  /// Quick action cards displayed in a 2-column grid.
  final List<QuickActionItem> actions;

  /// Optional localized empty-state headline when [actions] is empty.
  final String? emptyTitle;

  /// Optional supporting body text when [actions] is empty.
  final String? emptyMessage;

  /// Opens [QuickActionsSheet] with a blurred modal scrim and returns the
  /// chosen [QuickActionItem.id], or `null` if dismissed.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required List<QuickActionItem> actions,
    String? closeTooltip,
    String? emptyTitle,
    String? emptyMessage,
    bool enableBlur = true,
  }) {
    return AppBottomSheet.show<String>(
      context,
      title: title,
      showCloseButton: true,
      closeTooltip: closeTooltip,
      enableBlur: enableBlur,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s4,
        AppSpacing.pageMargin,
        AppSpacing.s24,
      ),
      builder: (_) => QuickActionsSheet(
        actions: actions,
        emptyTitle: emptyTitle,
        emptyMessage: emptyMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return EmptyState(
        icon: Icons.bolt_outlined,
        title: emptyTitle ?? '',
        message: emptyMessage,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final singleColumn = constraints.maxWidth < 260 || textScale > 1.25;

        if (singleColumn) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(actions.length, (index) {
              final item = actions[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < actions.length - 1 ? AppSpacing.s12 : 0,
                ),
                child: _QuickActionCard(
                  item: item,
                  onTap: item.enabled
                      ? () => Navigator.of(context).pop(item.id)
                      : null,
                ),
              );
            }),
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < actions.length; i += 2) {
          final left = actions[i];
          final right = i + 1 < actions.length ? actions[i + 1] : null;
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _QuickActionCard(
                      item: left,
                      onTap: left.enabled
                          ? () => Navigator.of(context).pop(left.id)
                          : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: right != null
                        ? _QuickActionCard(
                            item: right,
                            onTap: right.enabled
                                ? () => Navigator.of(context).pop(right.id)
                                : null,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
          if (i + 2 < actions.length) {
            rows.add(const SizedBox(height: AppSpacing.s12));
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.item, this.onTap});

  final QuickActionItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final toneColors = colors.status(item.tone);

    final Color badgeFill;
    final Color badgeIconColor;
    final Color? badgeBorder;

    if (!item.enabled) {
      badgeFill = colors.hoverSecondary;
      badgeIconColor = colors.textSubtle;
      badgeBorder = colors.border;
    } else if (item.isPrimary) {
      badgeFill = colors.brandPrimary;
      badgeIconColor = colors.onBrand;
      badgeBorder = null;
    } else {
      badgeFill = toneColors.fill;
      badgeIconColor = toneColors.text;
      badgeBorder = toneColors.border;
    }

    return AppCard(
      dense: true,
      onTap: onTap,
      backgroundColor: item.enabled ? colors.surface : colors.hoverSecondary,
      semanticLabel: '${item.title}. ${item.subtitle}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: badgeFill,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: badgeBorder != null
                  ? Border.all(color: badgeBorder)
                  : null,
            ),
            alignment: Alignment.center,
            child: Icon(
              item.icon,
              size: AppSpacing.iconMd,
              color: badgeIconColor,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
              color: item.enabled ? colors.textPrimary : colors.textSubtle,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: item.enabled ? colors.textSecondary : colors.textSubtle,
            ),
          ),
        ],
      ),
    );
  }
}
