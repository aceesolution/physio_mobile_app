import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_details_models.dart';

/// Card summarizing today's visit for the patient along with View Note /
/// billing actions.
class PatientTodayVisitCard extends StatelessWidget {
  /// Creates a [PatientTodayVisitCard].
  const PatientTodayVisitCard({
    required this.title,
    required this.visit,
    this.onSecondaryAction,
    this.onPrimaryAction,
    super.key,
  });

  /// Localized card heading (e.g. `"Today's visit"`).
  final String title;

  /// Visit status, time, and action labels.
  final PatientTodayVisit visit;

  /// Callback for the secondary outlined button.
  final VoidCallback? onSecondaryAction;

  /// Callback for the primary brand button.
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasSecondary =
        visit.secondaryActionLabel != null &&
        visit.secondaryActionLabel!.isNotEmpty;
    final hasPrimary =
        visit.primaryActionLabel != null &&
        visit.primaryActionLabel!.isNotEmpty;

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          visit.timeLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.tabular(
            (textTheme.titleMedium ?? const TextStyle()).copyWith(
              color: colors.info.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    final badge = StatusBadge(
      label: visit.statusLabel,
      tone: visit.statusTone,
      icon: visit.statusIcon,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              if (constraints.maxWidth < 240 || textScale > 1.25) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    left,
                    const SizedBox(height: AppSpacing.s8),
                    badge,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: left),
                  const SizedBox(width: AppSpacing.s8),
                  badge,
                ],
              );
            },
          ),
          if (hasSecondary || hasPrimary) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final bothPresent = hasSecondary && hasPrimary;
                final stackVertically =
                    bothPresent &&
                    (constraints.maxWidth < 260 || textScale > 1.2);

                final secondaryBtn = hasSecondary
                    ? AppButton(
                        label: visit.secondaryActionLabel!,
                        variant: AppButtonVariant.secondary,
                        isFullWidth: true,
                        onPressed: visit.isSecondaryActionEnabled
                            ? onSecondaryAction
                            : null,
                      )
                    : null;
                final primaryBtn = hasPrimary
                    ? AppButton(
                        label: visit.primaryActionLabel!,
                        variant: AppButtonVariant.primary,
                        isFullWidth: true,
                        onPressed: visit.isPrimaryActionEnabled
                            ? onPrimaryAction
                            : null,
                      )
                    : null;

                if (!bothPresent) return primaryBtn ?? secondaryBtn!;

                if (stackVertically) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      primaryBtn!,
                      const SizedBox(height: AppSpacing.s8),
                      secondaryBtn!,
                    ],
                  );
                }

                return Row(
                  children: <Widget>[
                    Expanded(child: secondaryBtn!),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(child: primaryBtn!),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
