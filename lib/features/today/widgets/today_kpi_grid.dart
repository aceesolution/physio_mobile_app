import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/today_view_models.dart';

/// 2x2 KPI summary grid displayed at the top of the Today screen.
class TodayKpiGrid extends StatelessWidget {
  /// Creates a [TodayKpiGrid].
  const TodayKpiGrid({
    required this.summary,
    required this.strings,
    this.onAppointmentsTap,
    this.onNewPatientsTap,
    this.onCollectedTap,
    this.onPendingDuesTap,
    super.key,
  });

  /// Metrics displayed across the four cards.
  final TodayKpiSummary summary;

  /// Localized card headings and currency symbol.
  final TodayScreenStrings strings;

  /// Optional tap callback for the Appointments Today card.
  final VoidCallback? onAppointmentsTap;

  /// Optional tap callback for the New Patients card.
  final VoidCallback? onNewPatientsTap;

  /// Optional tap callback for the Collected Today card.
  final VoidCallback? onCollectedTap;

  /// Optional tap callback for the Pending Dues card.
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
                  title: strings.kpiAppointmentsTitle,
                  valueWidget: Text(
                    summary.appointmentsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtitle: summary.appointmentsSubtext,
                  subtitleColor: colors.info.text,
                  onTap: onAppointmentsTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _KpiMetricCard(
                  title: strings.kpiNewPatientsTitle,
                  valueWidget: Text(
                    summary.newPatientsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtitle: summary.newPatientsSubtext,
                  subtitleColor: summary.isNewPatientsPositive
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
                  title: strings.kpiCollectedTitle,
                  valueWidget: MoneyText(
                    amount: summary.collectedAmount,
                    currencySymbol: strings.currencySymbol,
                    showDecimals: false,
                    emphasis: MoneyEmphasis.normal,
                    style: textTheme.headlineSmall ?? const TextStyle(),
                  ),
                  subtitle: summary.collectedSubtext,
                  subtitleColor: colors.textSecondary,
                  onTap: onCollectedTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _KpiMetricCard(
                  title: strings.kpiPendingDuesTitle,
                  valueWidget: MoneyText(
                    amount: summary.pendingDuesAmount,
                    currencySymbol: strings.currencySymbol,
                    showDecimals: false,
                    emphasis: MoneyEmphasis.warning,
                    style: textTheme.headlineSmall ?? const TextStyle(),
                  ),
                  subtitle: summary.pendingDuesSubtext,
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
