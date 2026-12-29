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
                  icon: Icons.event_available_outlined,
                  tone: StatusTone.info,
                  valueWidget: Text(
                    appointmentsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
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
                  icon: Icons.person_add_alt_1_outlined,
                  tone: StatusTone.success,
                  valueWidget: Text(
                    newPatientsCountText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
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
                  icon: Icons.account_balance_wallet_outlined,
                  tone: StatusTone.neutral,
                  valueWidget: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      amount: collectedAmount,
                      currencySymbol: currencySymbol,
                      showDecimals: false,
                      emphasis: MoneyEmphasis.normal,
                      style: (textTheme.headlineSmall ?? const TextStyle())
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                    ),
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
                  icon: Icons.receipt_long_outlined,
                  tone: StatusTone.warning,
                  valueWidget: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      amount: pendingDuesAmount,
                      currencySymbol: currencySymbol,
                      showDecimals: false,
                      emphasis: pendingDuesAmount > 0
                          ? MoneyEmphasis.warning
                          : MoneyEmphasis.normal,
                      style: (textTheme.headlineSmall ?? const TextStyle())
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                    ),
                  ),
                  subtitle: pendingDuesSubtext,
                  subtitleColor: pendingDuesAmount > 0
                      ? colors.warning.text
                      : colors.textSecondary,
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
    required this.icon,
    required this.tone,
    required this.valueWidget,
    required this.subtitle,
    required this.subtitleColor,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final StatusTone tone;
  final Widget valueWidget;
  final String subtitle;
  final Color subtitleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.55,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: toneColors.fill,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: toneColors.border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 15, color: toneColors.text),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              valueWidget,
              if (subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
