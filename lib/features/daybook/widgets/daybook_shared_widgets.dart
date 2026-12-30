import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

@immutable
class DayBookEntryItem {
  const DayBookEntryItem({
    required this.serialNumber,
    required this.patientCode,
    required this.patientName,
    this.totalSessionsText,
    this.attendedText,
    this.priceAmount,
    this.extraDetailsText,
    this.appointmentId,
    this.canUndo = false,
  });

  final int serialNumber;
  final String patientCode;
  final String patientName;
  final String? totalSessionsText;
  final String? attendedText;
  final num? priceAmount;
  final String? extraDetailsText;
  final String? appointmentId;
  final bool canUndo;
}

@immutable
class DayBookModeTotalItem {
  const DayBookModeTotalItem({required this.label, required this.amount});

  final String label;
  final num amount;
}

@immutable
class DayBookExpenseItem {
  const DayBookExpenseItem({
    required this.title,
    required this.amount,
    this.id,
    this.dateText,
    this.category,
    this.note,
    this.paidTo,
    this.referenceNo,
    this.modeLabel,
  });

  final String? id;
  final String title;
  final num amount;
  final String? dateText;
  final String? category;
  final String? note;
  final String? paidTo;
  final String? referenceNo;
  final String? modeLabel;
}

@immutable
class DayBookMonthDayItem {
  const DayBookMonthDayItem({
    required this.dayLabel,
    this.patientsText,
    this.billedAmount,
    this.collectedAmount,
    this.expensesAmount,
    this.netAmount,
    this.isClosed = false,
  });

  final String dayLabel;
  final String? patientsText;
  final num? billedAmount;
  final num? collectedAmount;
  final num? expensesAmount;
  final num? netAmount;
  final bool isClosed;
}

enum DayBookTab { register, expenses, month }

class DayBookSectionBadgeHeader extends StatelessWidget {
  const DayBookSectionBadgeHeader({
    required this.label,
    required this.icon,
    required this.tone,
    super.key,
  });

  final String label;
  final IconData icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: toneColors.fill,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 15, color: toneColors.text),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}

class DayBookKpiTile extends StatelessWidget {
  const DayBookKpiTile({
    required this.title,
    required this.icon,
    required this.tone,
    this.valueText,
    this.amount,
    this.currencySymbol = 'Rs.',
    this.amountColor,
    this.subtitle = '',
    this.subtitleColor,
    super.key,
  });

  final String title;
  final IconData icon;
  final StatusTone tone;
  final String? valueText;
  final num? amount;
  final String currencySymbol;
  final Color? amountColor;
  final String subtitle;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      dense: true,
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
              if (amount != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyText(
                    amount: amount!,
                    currencySymbol: currencySymbol,
                    showDecimals: false,
                    style: (textTheme.headlineSmall ?? const TextStyle())
                        .copyWith(
                          color: amountColor ?? colors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                  ),
                )
              else
                Text(
                  valueText?.isNotEmpty == true ? valueText! : '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tabular(
                    (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                      color: valueText?.isNotEmpty == true
                          ? colors.textPrimary
                          : colors.textSubtle,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              if (subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: subtitleColor ?? colors.textSecondary,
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

class DayBookStepIconButton extends StatelessWidget {
  const DayBookStepIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.canvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: onPressed != null ? colors.textPrimary : colors.textSubtle,
            ),
          ),
        ),
      ),
    );
  }
}

class DayBookAmountRow extends StatelessWidget {
  const DayBookAmountRow({
    required this.label,
    required this.amount,
    required this.currencySymbol,
    this.emphasized = false,
    super.key,
  });

  final String label;
  final num amount;
  final String currencySymbol;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: emphasized ? colors.textPrimary : colors.textSecondary,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        MoneyText(
          amount: amount,
          currencySymbol: currencySymbol,
          style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class DayBookCompactStat extends StatelessWidget {
  const DayBookCompactStat({
    required this.label,
    this.valueText,
    this.amount,
    this.currencySymbol = 'Rs.',
    super.key,
  });

  final String label;
  final String? valueText;
  final num? amount;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Text(
            '$label: ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
            ),
          ),
        ),
        if (amount != null)
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: MoneyText(
                amount: amount!,
                currencySymbol: currencySymbol,
                showDecimals: false,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        else
          Flexible(
            child: Text(
              valueText?.isNotEmpty == true ? valueText! : '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.tabular(
                (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: valueText?.isNotEmpty == true
                      ? colors.textSecondary
                      : colors.textSubtle,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
