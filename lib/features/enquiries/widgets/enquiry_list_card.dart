import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/enquiry_model.dart';

class EnquiryListCard extends StatelessWidget {
  const EnquiryListCard({required this.item, this.onTap, super.key});

  final EnquiryModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final toneColors = colors.status(item.statusTone);
    final displayName = item.name.isNotEmpty ? item.name : 'Unnamed enquiry';

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: displayName,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: item.statusTone == StatusTone.neutral
                  ? colors.border
                  : toneColors.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding + 3,
              AppSpacing.cardPadding,
              AppSpacing.cardPadding,
              AppSpacing.cardPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stack =
                        constraints.maxWidth < 230 || textScale > 1.25;
                    final nameText = Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.titleMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                    );
                    final badge = StatusBadge(
                      label: item.statusLabel,
                      tone: item.statusTone,
                    );

                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          nameText,
                          const SizedBox(height: AppSpacing.s4),
                          badge,
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        Expanded(child: nameText),
                        const SizedBox(width: AppSpacing.s8),
                        badge,
                      ],
                    );
                  },
                ),
                if (item.message.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    item.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s4,
                  children: <Widget>[
                    if (item.phone.isNotEmpty)
                      _MetaItem(
                        icon: Icons.phone_outlined,
                        text: item.phone,
                        tabular: true,
                      ),
                    if (item.preferredDate.isNotEmpty)
                      _MetaItem(
                        icon: Icons.calendar_today_outlined,
                        text: item.preferredDate,
                        tabular: true,
                      ),
                    if (item.page.isNotEmpty)
                      _MetaItem(icon: Icons.link_rounded, text: item.page),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
    this.tabular = false,
  });

  final IconData icon;
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = (textTheme.labelSmall ?? const TextStyle()).copyWith(
      color: colors.textSubtle,
      fontWeight: FontWeight.w500,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: colors.textSubtle),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tabular ? AppTextStyles.tabular(baseStyle) : baseStyle,
          ),
        ),
      ],
    );
  }
}
