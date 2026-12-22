import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_details_models.dart';

/// Card summarizing the patient's active rehabilitation plan, session progress
/// bar, and assigned physiotherapist.
class PatientRehabPlanCard extends StatelessWidget {
  /// Creates a [PatientRehabPlanCard].
  const PatientRehabPlanCard({required this.plan, this.onTap, super.key});

  /// Active rehabilitation plan details.
  final PatientRehabPlan plan;

  /// Optional tap callback.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final toneColor = colors.status(plan.statusTone).text;
    final clampedProgress = plan.progressValue.clamp(0.0, 1.0);

    return AppCard(
      onTap: onTap,
      semanticLabel: plan.conditionLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final statusText = Text(
                plan.statusLabel.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: toneColor,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
              );
              final sessionText = Text(
                plan.sessionProgressLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );

              if (constraints.maxWidth < 240 || textScale > 1.25) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    statusText,
                    const SizedBox(height: 2),
                    sessionText,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: statusText),
                  const SizedBox(width: AppSpacing.s8),
                  sessionText,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            plan.conditionLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          AppLinearLoader(
            value: clampedProgress,
            minHeight: 6,
            color: colors.brandPrimary,
            backgroundColor: colors.border,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            semanticLabel: plan.sessionProgressLabel,
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: <Widget>[
              Icon(
                Icons.medical_services_outlined,
                size: AppSpacing.iconSm,
                color: colors.info.text,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  plan.clinicianLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
