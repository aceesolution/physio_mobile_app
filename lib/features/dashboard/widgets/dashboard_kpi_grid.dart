import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class DashboardKpiGrid extends StatelessWidget {
  const DashboardKpiGrid({
    required this.appointmentsTitle,
    required this.newPatientsTitle,
    required this.collectedTitle,
    required this.duesTitle,
    required this.currencySymbol,
    required this.appointmentsValue,
    required this.appointmentsSubtext,
    required this.newPatientsValue,
    required this.collectedAmount,
    required this.collectedSubtext,
    required this.duesAmount,
    required this.duesSubtext,
    this.newPatientsSubtext,
    this.onAppointmentsTap,
    this.onNewPatientsTap,
    this.onCollectedTap,
    this.onDuesTap,
    super.key,
  });

  final String appointmentsTitle;
  final String newPatientsTitle;
  final String collectedTitle;
  final String duesTitle;
  final String currencySymbol;
  final String appointmentsValue;
  final String appointmentsSubtext;
  final String newPatientsValue;
  final String? newPatientsSubtext;
  final num collectedAmount;
  final String collectedSubtext;
  final num duesAmount;
  final String duesSubtext;
  final VoidCallback? onAppointmentsTap;
  final VoidCallback? onNewPatientsTap;
  final VoidCallback? onCollectedTap;
  final VoidCallback? onDuesTap;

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
                child: _DashboardKpiCard(
                  title: appointmentsTitle,
                  icon: Icons.event_available_outlined,
                  tone: StatusTone.neutral,
                  valueWidget: Text(
                    appointmentsValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtext: appointmentsSubtext,
                  onTap: onAppointmentsTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _DashboardKpiCard(
                  title: newPatientsTitle,
                  icon: Icons.person_add_alt_1_outlined,
                  tone: StatusTone.info,
                  valueWidget: Text(
                    newPatientsValue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.tabular(
                      (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  subtext: newPatientsSubtext,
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
                child: _DashboardKpiCard(
                  title: collectedTitle,
                  icon: Icons.account_balance_wallet_outlined,
                  tone: StatusTone.success,
                  valueWidget: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      amount: collectedAmount,
                      currencySymbol: currencySymbol,
                      showDecimals: true,
                      emphasis: MoneyEmphasis.normal,
                      style: textTheme.headlineSmall ?? const TextStyle(),
                    ),
                  ),
                  subtext: collectedSubtext,
                  onTap: onCollectedTap,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _DashboardKpiCard(
                  title: duesTitle,
                  icon: Icons.receipt_long_outlined,
                  tone: StatusTone.warning,
                  valueWidget: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      amount: duesAmount,
                      currencySymbol: currencySymbol,
                      showDecimals: true,
                      emphasis: duesAmount > 0
                          ? MoneyEmphasis.warning
                          : MoneyEmphasis.normal,
                      style: textTheme.headlineSmall ?? const TextStyle(),
                    ),
                  ),
                  subtext: duesSubtext,
                  onTap: onDuesTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardKpiCard extends StatelessWidget {
  const _DashboardKpiCard({
    required this.title,
    required this.icon,
    required this.tone,
    required this.valueWidget,
    this.subtext,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final StatusTone tone;
  final Widget valueWidget;
  final String? subtext;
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
                    color: colors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: toneColors.fill,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  border: Border.all(color: toneColors.border),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: AppSpacing.iconSm,
                  color: toneColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              valueWidget,
              if (subtext != null && subtext!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtext!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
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
