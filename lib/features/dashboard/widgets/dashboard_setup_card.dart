import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class DashboardSetupCard extends StatelessWidget {
  const DashboardSetupCard({
    required this.title,
    required this.completedSteps,
    required this.totalSteps,
    required this.ctaLabel,
    required this.onContinue,
    this.nextStepLabel,
    super.key,
  });

  final String title;
  final int completedSteps;
  final int totalSteps;
  final String? nextStepLabel;
  final String ctaLabel;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final safeTotal = totalSteps > 0 ? totalSteps : 1;
    final progress = (completedSteps / safeTotal).clamp(0.0, 1.0);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: (textTheme.headlineSmall ?? const TextStyle())
                      .copyWith(color: colors.textPrimary),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Text(
                '$completedSteps/$totalSteps',
                style: AppTextStyles.tabular(
                  (textTheme.labelMedium ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          AppLinearLoader(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          if (nextStepLabel != null && nextStepLabel!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Text(
              nextStepLabel!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: ctaLabel,
            variant: AppButtonVariant.primary,
            isFullWidth: true,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}
