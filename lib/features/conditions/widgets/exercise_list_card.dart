import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/exercise_model.dart';

class ExerciseListCard extends StatelessWidget {
  const ExerciseListCard({required this.item, this.onTap, super.key});

  final ExerciseModel item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasNepali = item.nameNe.isNotEmpty;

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
        if (item.metaLabel.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Text(
            item.metaLabel,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
            ),
          ),
        ],
      ],
    );

    final prescription = Text(
      item.prescriptionLabel,
      style: AppTextStyles.tabular(
        (textTheme.labelMedium ?? const TextStyle()).copyWith(
          color: colors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return AppCard(
      dense: true,
      onTap: onTap,
      semanticLabel: item.name,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final stackPrescription =
              constraints.maxWidth < 300 || textScale > 1.2;

          if (stackPrescription) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                titleBlock,
                const SizedBox(height: AppSpacing.s8),
                prescription,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(child: titleBlock),
              const SizedBox(width: AppSpacing.s12),
              prescription,
            ],
          );
        },
      ),
    );
  }
}
