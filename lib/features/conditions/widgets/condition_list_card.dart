import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/condition_model.dart';

class ConditionListCard extends StatelessWidget {
  const ConditionListCard({required this.item, this.onTap, super.key});

  final ConditionModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasNepali = item.nameNe.isNotEmpty;
    final hasTemplates = item.templateCount > 0;
    final templateLabel = item.templateCount == 1
        ? '1 template'
        : '${item.templateCount} templates';

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          item.name,
          style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (hasNepali) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            item.nameNe,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s4),
        Text(
          item.metaLabel,
          style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
            color: colors.textSubtle,
          ),
        ),
      ],
    );

    final badge = _TemplateCountPill(label: templateLabel);

    return AppCard(
      dense: true,
      onTap: onTap,
      semanticLabel: item.name,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final stackBadge =
              hasTemplates && (constraints.maxWidth < 260 || textScale > 1.25);

          if (stackBadge) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                titleBlock,
                const SizedBox(height: AppSpacing.s8),
                badge,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: titleBlock),
              if (hasTemplates) ...<Widget>[
                const SizedBox(width: AppSpacing.s12),
                badge,
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TemplateCountPill extends StatelessWidget {
  const _TemplateCountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final toneColors = context.appColors.status(StatusTone.info);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: toneColors.fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: toneColors.border),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
          color: toneColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
