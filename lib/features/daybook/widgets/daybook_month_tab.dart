import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import 'daybook_shared_widgets.dart';

class DayBookMonthTab extends StatelessWidget {
  const DayBookMonthTab({
    required this.currencySymbol,
    required this.monthOptions,
    required this.yearOptions,
    required this.monthDays,
    required this.monthExpensesByCategory,
    this.selectedMonthId,
    this.selectedYearId,
    this.monthHeadingText,
    this.monthVisitsText,
    this.monthBilledAmount,
    this.monthCollectedAmount,
    this.monthExpensesAmount,
    this.monthNetAmount,
    this.monthContent,
    this.onMonthChanged,
    this.onYearChanged,
    super.key,
  });

  final String currencySymbol;
  final List<AppDropdownOption<String>> monthOptions;
  final String? selectedMonthId;
  final List<AppDropdownOption<String>> yearOptions;
  final String? selectedYearId;
  final String? monthHeadingText;
  final String? monthVisitsText;
  final num? monthBilledAmount;
  final num? monthCollectedAmount;
  final num? monthExpensesAmount;
  final num? monthNetAmount;
  final List<DayBookMonthDayItem> monthDays;
  final List<DayBookModeTotalItem> monthExpensesByCategory;
  final Widget? monthContent;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;

  @override
  Widget build(BuildContext context) {
    if (monthContent != null) {
      return monthContent!;
    }

    final hasSummary =
        monthVisitsText != null ||
        monthCollectedAmount != null ||
        monthExpensesAmount != null ||
        monthNetAmount != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MonthFilterCard(
          monthOptions: monthOptions,
          selectedMonthId: selectedMonthId,
          yearOptions: yearOptions,
          selectedYearId: selectedYearId,
          onMonthChanged: onMonthChanged,
          onYearChanged: onYearChanged,
        ),
        const AppGap.s16(),
        _MonthKpiGrid(
          currencySymbol: currencySymbol,
          visitsText: monthVisitsText,
          collectedAmount: monthCollectedAmount,
          expensesAmount: monthExpensesAmount,
          netAmount: monthNetAmount,
        ),
        const AppGap.s16(),
        if (monthDays.isEmpty && !hasSummary)
          const EmptyState(
            icon: Icons.calendar_view_month_outlined,
            title: 'No monthly summary yet',
            message: 'Monthly Day Book totals will appear here once loaded.',
          )
        else ...<Widget>[
          _MonthDailyBreakdownCard(
            headingText: monthHeadingText,
            days: monthDays,
            currencySymbol: currencySymbol,
            totalVisitsText: monthVisitsText,
            totalBilledAmount: monthBilledAmount,
            totalCollectedAmount: monthCollectedAmount,
            totalExpensesAmount: monthExpensesAmount,
            totalNetAmount: monthNetAmount,
          ),
          const AppGap.s16(),
          _ExpensesByCategoryCard(
            items: monthExpensesByCategory,
            currencySymbol: currencySymbol,
          ),
        ],
      ],
    );
  }
}

class _MonthFilterCard extends StatelessWidget {
  const _MonthFilterCard({
    required this.monthOptions,
    required this.yearOptions,
    this.selectedMonthId,
    this.selectedYearId,
    this.onMonthChanged,
    this.onYearChanged,
  });

  final List<AppDropdownOption<String>> monthOptions;
  final String? selectedMonthId;
  final List<AppDropdownOption<String>> yearOptions;
  final String? selectedYearId;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;

  @override
  Widget build(BuildContext context) {
    final monthField = AppDropdownField<String>(
      hintText: 'Month',
      enabled: monthOptions.isNotEmpty && onMonthChanged != null,
      value: selectedMonthId,
      options: monthOptions,
      onChanged: onMonthChanged,
    );
    final yearField = AppDropdownField<String>(
      hintText: 'Year',
      enabled: yearOptions.isNotEmpty && onYearChanged != null,
      value: selectedYearId,
      options: yearOptions,
      onChanged: onYearChanged,
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          if (constraints.maxWidth < 250 || textScale > 1.2) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[monthField, const AppGap.s8(), yearField],
            );
          }
          return Row(
            children: <Widget>[
              Expanded(flex: 3, child: monthField),
              const SizedBox(width: AppSpacing.s8),
              Expanded(flex: 2, child: yearField),
            ],
          );
        },
      ),
    );
  }
}

class _MonthKpiGrid extends StatelessWidget {
  const _MonthKpiGrid({
    required this.currencySymbol,
    this.visitsText,
    this.collectedAmount,
    this.expensesAmount,
    this.netAmount,
  });

  final String currencySymbol;
  final String? visitsText;
  final num? collectedAmount;
  final num? expensesAmount;
  final num? netAmount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final netColor = netAmount == null
        ? colors.textSubtle
        : (netAmount! < 0 ? colors.danger.text : colors.textPrimary);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: DayBookKpiTile(
                  title: 'Patients (visits)',
                  icon: Icons.people_outline_rounded,
                  tone: StatusTone.info,
                  valueText: visitsText,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: DayBookKpiTile(
                  title: 'Collected',
                  icon: Icons.account_balance_wallet_outlined,
                  tone: StatusTone.success,
                  amount: collectedAmount,
                  currencySymbol: currencySymbol,
                ),
              ),
            ],
          ),
        ),
        const AppGap.s12(),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: DayBookKpiTile(
                  title: 'Expenses',
                  icon: Icons.payments_outlined,
                  tone: StatusTone.warning,
                  amount: expensesAmount,
                  currencySymbol: currencySymbol,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: DayBookKpiTile(
                  title: 'Net',
                  icon: Icons.trending_up_rounded,
                  tone: (netAmount != null && netAmount! < 0)
                      ? StatusTone.danger
                      : StatusTone.neutral,
                  amount: netAmount,
                  currencySymbol: currencySymbol,
                  amountColor: netColor,
                  subtitle: 'Collected − expenses',
                  subtitleColor: (netAmount != null && netAmount! < 0)
                      ? colors.danger.text
                      : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthDailyBreakdownCard extends StatelessWidget {
  const _MonthDailyBreakdownCard({
    required this.days,
    required this.currencySymbol,
    this.headingText,
    this.totalVisitsText,
    this.totalBilledAmount,
    this.totalCollectedAmount,
    this.totalExpensesAmount,
    this.totalNetAmount,
  });

  final String? headingText;
  final List<DayBookMonthDayItem> days;
  final String currencySymbol;
  final String? totalVisitsText;
  final num? totalBilledAmount;
  final num? totalCollectedAmount;
  final num? totalExpensesAmount;
  final num? totalNetAmount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasTotals =
        totalVisitsText != null ||
        totalBilledAmount != null ||
        totalCollectedAmount != null ||
        totalExpensesAmount != null ||
        totalNetAmount != null;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Text(
              (headingText?.trim().isNotEmpty == true
                      ? headingText!.trim()
                      : 'Daily breakdown')
                  .toUpperCase(),
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
              ),
            ),
          ),
          const AppDivider(),
          if (days.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Text(
                'No daily records loaded.',
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                ),
              ),
            )
          else
            ...List<Widget>.generate(days.length, (index) {
              final day = days[index];
              final netNegative = day.netAmount != null && day.netAmount! < 0;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    day.dayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.tabular(
                                      (textTheme.titleSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  if (day.isClosed)
                                    const StatusBadge(
                                      label: 'Closed',
                                      tone: StatusTone.neutral,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            if (day.netAmount != null)
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: MoneyText(
                                    amount: day.netAmount!,
                                    currencySymbol: currencySymbol,
                                    style:
                                        (textTheme.bodySmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: netNegative
                                                  ? colors.danger.text
                                                  : colors.textPrimary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                  ),
                                ),
                              )
                            else
                              Text(
                                '—',
                                style:
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(color: colors.textSubtle),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: AppSpacing.s12,
                          runSpacing: 2,
                          children: <Widget>[
                            DayBookCompactStat(
                              label: 'Patients',
                              valueText: day.patientsText,
                            ),
                            DayBookCompactStat(
                              label: 'Billed',
                              amount: day.billedAmount,
                              currencySymbol: currencySymbol,
                            ),
                            DayBookCompactStat(
                              label: 'Collected',
                              amount: day.collectedAmount,
                              currencySymbol: currencySymbol,
                            ),
                            DayBookCompactStat(
                              label: 'Expenses',
                              amount: day.expensesAmount,
                              currencySymbol: currencySymbol,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (index < days.length - 1) const AppDivider(),
                ],
              );
            }),
          if (hasTotals) ...<Widget>[
            const AppDivider(),
            Container(
              color: colors.canvas,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Total',
                          style: (textTheme.titleSmall ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      if (totalNetAmount != null)
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: MoneyText(
                              amount: totalNetAmount!,
                              currencySymbol: currencySymbol,
                              style: (textTheme.titleSmall ?? const TextStyle())
                                  .copyWith(
                                    color: totalNetAmount! < 0
                                        ? colors.danger.text
                                        : colors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: AppSpacing.s12,
                    runSpacing: 2,
                    children: <Widget>[
                      DayBookCompactStat(
                        label: 'Patients',
                        valueText: totalVisitsText,
                      ),
                      DayBookCompactStat(
                        label: 'Billed',
                        amount: totalBilledAmount,
                        currencySymbol: currencySymbol,
                      ),
                      DayBookCompactStat(
                        label: 'Collected',
                        amount: totalCollectedAmount,
                        currencySymbol: currencySymbol,
                      ),
                      DayBookCompactStat(
                        label: 'Expenses',
                        amount: totalExpensesAmount,
                        currencySymbol: currencySymbol,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpensesByCategoryCard extends StatelessWidget {
  const _ExpensesByCategoryCard({
    required this.items,
    required this.currencySymbol,
  });

  final List<DayBookModeTotalItem> items;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Expenses by category',
            style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const AppGap.s12(),
          if (items.isEmpty)
            Text(
              'No expenses by category loaded.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
              ),
            )
          else
            ...List<Widget>.generate(items.length, (index) {
              final item = items[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? 8 : 0,
                ),
                child: DayBookAmountRow(
                  label: item.label,
                  amount: item.amount,
                  currencySymbol: currencySymbol,
                ),
              );
            }),
        ],
      ),
    );
  }
}
