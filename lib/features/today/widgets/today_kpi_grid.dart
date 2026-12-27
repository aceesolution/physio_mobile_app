import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class TodayKpiGrid extends StatelessWidget {
  const TodayKpiGrid({
    required this.appointmentsTitle,
    required this.newPatientsTitle,
    required this.collectedTitle,
    required this.pendingDuesTitle,
    required this.currencySymbol,
    required this.appointmentsCountText,
    required this.appointmentsSubtext,
    required this.newPatientsCountText,
    required this.newPatientsSubtext,
    required this.collectedAmount,
    required this.collectedSubtext,
    required this.pendingDuesAmount,
    required this.pendingDuesSubtext,
    this.isNewPatientsPositive = true,
    this.onAppointmentsTap,
    this.onNewPatientsTap,
    this.onCollectedTap,
    this.onPendingDuesTap,
    super.key,
  });

  final String appointmentsTitle;
  final String newPatientsTitle;
  final String collectedTitle;
  final String pendingDuesTitle;
  final String currencySymbol;
  final String appointmentsCountText;
  final String appointmentsSubtext;
  final String newPatientsCountText;
  final String newPatientsSubtext;
  final num collectedAmount;
  final String collectedSubtext;
  final num pendingDuesAmount;
  final String pendingDuesSubtext;
  final bool isNewPatientsPositive;
  final VoidCallback? onAppointmentsTap;
  final VoidCallback? onNewPatientsTap;
  final VoidCallback? onCollectedTap;
  final VoidCallback? onPendingDuesTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _KpiMetricCard(
                  title: appointmentsTitle,
                  valueWidget: Text(
                    appointmentsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtitle: appointmentsSubtext,
                  subtitleColor: colors.info.text,
                  onTap: onAppointmentsTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _KpiMetricCard(
                  title: newPatientsTitle,
                  valueWidget: Text(
                    newPatientsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtitle: newPatientsSubtext,
                  subtitleColor: isNewPatientsPositive
                      ? colors.success.text
                      : colors.textSecondary,
                  onTap: onNewPatientsTap,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _KpiMetricCard(
                  title: collectedTitle,
                  valueWidget: MoneyText(
                    amount: collectedAmount,
                    currencySymbol: currencySymbol,
                    showDecimals: false,
                    emphasis: MoneyEmphasis.normal,
                    style: textTheme.headlineSmall ?? const TextStyle(),
                  ),
                  subtitle: collectedSubtext,
                  subtitleColor: colors.textSecondary,
                  onTap: onCollectedTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _KpiMetricCard(
                  title: pendingDuesTitle,
                  valueWidget: MoneyText(
                    amount: pendingDuesAmount,
                    currencySymbol: currencySymbol,
                    showDecimals: false,
                    emphasis: MoneyEmphasis.warning,
                    style: textTheme.headlineSmall ?? const TextStyle(),
                  ),
                  subtitle: pendingDuesSubtext,
                  subtitleColor: colors.textSecondary,
                  onTap: onPendingDuesTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.title,
    required this.valueWidget,
    required this.subtitle,
    required this.subtitleColor,
    this.onTap,
  });

  final String title;
  final Widget valueWidget;
  final String subtitle;
  final Color subtitleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      dense: true,
      onTap: onTap,
      semanticLabel: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.max,
        children: <Widget>[
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          valueWidget,
          const SizedBox(height: AppSpacing.s4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}
