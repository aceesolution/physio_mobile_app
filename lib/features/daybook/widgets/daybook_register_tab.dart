import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import 'daybook_shared_widgets.dart';

class DayBookRegisterTab extends StatelessWidget {
  const DayBookRegisterTab({
    required this.currencySymbol,
    required this.physioOptions,
    required this.modeOptions,
    required this.entries,
    required this.collectedByMode,
    required this.expenses,
    required this.moreDetails,
    required this.onToggleMoreDetails,
    this.selectedDateText,
    this.calendarSystemText,
    this.summaryDateText,
    this.summaryWeekdayText,
    this.summaryMetaText,
    this.isDayOpen,
    this.expectedDrawerCash,
    this.selectedPhysioId,
    this.selectedModeId,
    this.registerPatientsText,
    this.registerExpensesAmount,
    this.registerFooterSummary,
    this.registerFooterTotal,
    this.totalCollectedAmount,
    this.duesCollectedAmount,
    this.duesCreatedAmount,
    this.onPreviousDay,
    this.onNextDay,
    this.onDateTap,
    this.onPhysioChanged,
    this.onModeChanged,
    this.onAddSessionTap,
    this.onPrintTap,
    this.onExportCsvTap,
    this.onAccountantExportTap,
    this.onCloseDayTap,
    this.onAddExpenseTap,
    this.onEntryTap,
    this.onUndoEntryTap,
    super.key,
  });

  final String currencySymbol;
  final String? selectedDateText;
  final String? calendarSystemText;
  final String? summaryDateText;
  final String? summaryWeekdayText;
  final String? summaryMetaText;
  final bool? isDayOpen;
  final num? expectedDrawerCash;
  final List<AppDropdownOption<String>> physioOptions;
  final String? selectedPhysioId;
  final List<AppDropdownOption<String>> modeOptions;
  final String? selectedModeId;
  final List<DayBookEntryItem> entries;
  final String? registerPatientsText;
  final num? registerExpensesAmount;
  final String? registerFooterSummary;
  final num? registerFooterTotal;
  final List<DayBookModeTotalItem> collectedByMode;
  final num? totalCollectedAmount;
  final num? duesCollectedAmount;
  final num? duesCreatedAmount;
  final List<DayBookExpenseItem> expenses;
  final bool moreDetails;
  final ValueChanged<bool> onToggleMoreDetails;
  final VoidCallback? onPreviousDay;
  final VoidCallback? onNextDay;
  final VoidCallback? onDateTap;
  final ValueChanged<String?>? onPhysioChanged;
  final ValueChanged<String?>? onModeChanged;
  final VoidCallback? onAddSessionTap;
  final VoidCallback? onPrintTap;
  final VoidCallback? onExportCsvTap;
  final VoidCallback? onAccountantExportTap;
  final VoidCallback? onCloseDayTap;
  final VoidCallback? onAddExpenseTap;
  final ValueChanged<DayBookEntryItem>? onEntryTap;
  final ValueChanged<DayBookEntryItem>? onUndoEntryTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasDateBadge =
        (summaryDateText != null && summaryDateText!.isNotEmpty) ||
        (summaryWeekdayText != null && summaryWeekdayText!.isNotEmpty);
    final hasRegisterKpis =
        registerPatientsText != null ||
        totalCollectedAmount != null ||
        expectedDrawerCash != null ||
        duesCreatedAmount != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasDateBadge) ...<Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Flexible(
                    child: Text(
                      <String>[
                        if (summaryDateText != null &&
                            summaryDateText!.isNotEmpty)
                          summaryDateText!,
                        if (summaryWeekdayText != null &&
                            summaryWeekdayText!.isNotEmpty)
                          summaryWeekdayText!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(
                        (textTheme.labelMedium ?? const TextStyle()).copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const AppGap.s12(),
        ],
        _ControlsCard(
          selectedDateText: selectedDateText,
          calendarSystemText: calendarSystemText,
          physioOptions: physioOptions,
          selectedPhysioId: selectedPhysioId,
          modeOptions: modeOptions,
          selectedModeId: selectedModeId,
          onPreviousDay: onPreviousDay,
          onNextDay: onNextDay,
          onDateTap: onDateTap,
          onPhysioChanged: onPhysioChanged,
          onModeChanged: onModeChanged,
        ),
        if (hasRegisterKpis) ...<Widget>[
          const AppGap.s16(),
          _RegisterKpiGrid(
            currencySymbol: currencySymbol,
            patientsText: registerPatientsText,
            patientsSubtext: summaryMetaText,
            collectedAmount: totalCollectedAmount,
            expectedCash: expectedDrawerCash,
            isDayOpen: isDayOpen,
            duesAmount: duesCreatedAmount,
            expensesAmount: registerExpensesAmount,
          ),
        ],
        if (isDayOpen != null ||
            expectedDrawerCash != null ||
            onCloseDayTap != null) ...<Widget>[
          const AppGap.s12(),
          _DrawerStatusCard(
            isDayOpen: isDayOpen,
            expectedCash: expectedDrawerCash,
            currencySymbol: currencySymbol,
            onCloseDayTap: onCloseDayTap,
          ),
        ],
        const AppGap.s16(),
        _ActionToolbar(
          onAddSessionTap: onAddSessionTap,
          onPrintTap: onPrintTap,
          onExportCsvTap: onExportCsvTap,
          onAccountantExportTap: onAccountantExportTap,
        ),
        const AppGap.s24(),
        Row(
          children: <Widget>[
            const Expanded(
              child: DayBookSectionBadgeHeader(
                label: 'Register',
                icon: Icons.receipt_long_outlined,
                tone: StatusTone.info,
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => onToggleMoreDetails(!moreDetails),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: moreDetails,
                        onChanged: (value) =>
                            onToggleMoreDetails(value ?? false),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'More details',
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const AppGap.s8(),
        if (entries.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No entries on this day.',
            message: 'Recorded sessions and payments will appear here.',
          )
        else
          _RegisterCard(
            entries: entries,
            currencySymbol: currencySymbol,
            showMoreDetails: moreDetails,
            footerSummary: registerFooterSummary,
            footerTotal: registerFooterTotal,
            onEntryTap: onEntryTap,
            onUndoEntryTap: onUndoEntryTap,
          ),
        const AppGap.s20(),
        const DayBookSectionBadgeHeader(
          label: 'Collected by mode',
          icon: Icons.account_balance_wallet_outlined,
          tone: StatusTone.success,
        ),
        const AppGap.s8(),
        _CollectedByModeCard(
          items: collectedByMode,
          currencySymbol: currencySymbol,
          totalCollected: totalCollectedAmount,
          duesCollected: duesCollectedAmount,
          duesCreated: duesCreatedAmount,
        ),
        const AppGap.s20(),
        const DayBookSectionBadgeHeader(
          label: 'Expenses today',
          icon: Icons.payments_outlined,
          tone: StatusTone.warning,
        ),
        const AppGap.s8(),
        _ExpensesSummaryCard(
          expenses: expenses,
          currencySymbol: currencySymbol,
          onAddExpenseTap: onAddExpenseTap,
        ),
      ],
    );
  }
}

class _ControlsCard extends StatelessWidget {
  const _ControlsCard({
    required this.physioOptions,
    required this.modeOptions,
    this.selectedDateText,
    this.calendarSystemText,
    this.selectedPhysioId,
    this.selectedModeId,
    this.onPreviousDay,
    this.onNextDay,
    this.onDateTap,
    this.onPhysioChanged,
    this.onModeChanged,
  });

  final String? selectedDateText;
  final String? calendarSystemText;
  final List<AppDropdownOption<String>> physioOptions;
  final String? selectedPhysioId;
  final List<AppDropdownOption<String>> modeOptions;
  final String? selectedModeId;
  final VoidCallback? onPreviousDay;
  final VoidCallback? onNextDay;
  final VoidCallback? onDateTap;
  final ValueChanged<String?>? onPhysioChanged;
  final ValueChanged<String?>? onModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasDate =
        selectedDateText != null && selectedDateText!.trim().isNotEmpty;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              DayBookStepIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous day',
                onPressed: onPreviousDay,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Material(
                  color: colors.canvas,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: colors.border),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onDateTap,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            flex: 3,
                            child: Text(
                              hasDate ? selectedDateText! : 'Select date',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.tabular(
                                (textTheme.bodyMedium ?? const TextStyle())
                                    .copyWith(
                                      color: hasDate
                                          ? colors.textPrimary
                                          : colors.textSubtle,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ),
                          if (calendarSystemText != null &&
                              calendarSystemText!.isNotEmpty) ...<Widget>[
                            const SizedBox(width: 6),
                            Flexible(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: colors.border),
                                ),
                                child: Text(
                                  calendarSystemText!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              DayBookStepIconButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next day',
                onPressed: onNextDay,
              ),
            ],
          ),
          const AppGap.s12(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 280 || textScale > 1.2;

              final physioField = AppDropdownField<String>(
                hintText: 'All physios',
                enabled: physioOptions.isNotEmpty && onPhysioChanged != null,
                value: selectedPhysioId,
                options: physioOptions,
                onChanged: onPhysioChanged,
              );

              final modeField = AppDropdownField<String>(
                hintText: 'All modes',
                enabled: modeOptions.isNotEmpty && onModeChanged != null,
                value: selectedModeId,
                options: modeOptions,
                onChanged: onModeChanged,
              );

              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[physioField, const AppGap.s8(), modeField],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: physioField),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: modeField),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RegisterKpiGrid extends StatelessWidget {
  const _RegisterKpiGrid({
    required this.currencySymbol,
    this.patientsText,
    this.patientsSubtext,
    this.collectedAmount,
    this.expectedCash,
    this.isDayOpen,
    this.duesAmount,
    this.expensesAmount,
  });

  final String currencySymbol;
  final String? patientsText;
  final String? patientsSubtext;
  final num? collectedAmount;
  final num? expectedCash;
  final bool? isDayOpen;
  final num? duesAmount;
  final num? expensesAmount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasDues = duesAmount != null && duesAmount! > 0;
    final drawerLabel = isDayOpen == null
        ? ''
        : (isDayOpen! ? 'Drawer open' : 'Drawer closed');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: DayBookKpiTile(
                  title: 'Patients',
                  icon: Icons.event_available_outlined,
                  tone: StatusTone.info,
                  valueText: patientsText,
                  subtitle: patientsSubtext ?? '',
                  subtitleColor: colors.info.text,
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
                  subtitle: 'Whole day',
                  subtitleColor: colors.textSecondary,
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
                  title: 'Expected Cash',
                  icon: Icons.payments_outlined,
                  tone: StatusTone.neutral,
                  amount: expectedCash,
                  currencySymbol: currencySymbol,
                  subtitle: drawerLabel,
                  subtitleColor: isDayOpen == false
                      ? colors.textSecondary
                      : colors.success.text,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: DayBookKpiTile(
                  title: 'Dues Created',
                  icon: Icons.receipt_long_outlined,
                  tone: hasDues ? StatusTone.warning : StatusTone.neutral,
                  amount: duesAmount,
                  currencySymbol: currencySymbol,
                  amountColor: hasDues
                      ? colors.warning.text
                      : colors.textPrimary,
                  subtitle: expensesAmount != null && expensesAmount! > 0
                      ? 'Expenses: $currencySymbol ${expensesAmount!.toStringAsFixed(0)}'
                      : 'Unpaid today',
                  subtitleColor: hasDues
                      ? colors.warning.text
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

class _DrawerStatusCard extends StatelessWidget {
  const _DrawerStatusCard({
    required this.currencySymbol,
    this.isDayOpen,
    this.expectedCash,
    this.onCloseDayTap,
  });

  final bool? isDayOpen;
  final num? expectedCash;
  final String currencySymbol;
  final VoidCallback? onCloseDayTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final open = isDayOpen ?? true;
    final tone = open ? StatusTone.success : StatusTone.neutral;
    final toneColors = colors.status(tone);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(color: toneColors.text),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16 + 3,
              AppSpacing.s12,
              AppSpacing.s16,
              AppSpacing.s12,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final stack = constraints.maxWidth < 260 || textScale > 1.25;

                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    StatusBadge(label: open ? 'Open' : 'Closed', tone: tone),
                    if (expectedCash != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            'Expected cash in drawer',
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(color: colors.textSecondary),
                          ),
                          MoneyText(
                            amount: expectedCash!,
                            currencySymbol: currencySymbol,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );

                final action = AppButton(
                  label: open ? 'Close day' : 'Reopen day',
                  size: AppButtonSize.compact,
                  variant: open
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  onPressed: onCloseDayTap,
                );

                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[info, const AppGap.s12(), action],
                  );
                }

                return Row(
                  children: <Widget>[
                    Expanded(child: info),
                    const SizedBox(width: AppSpacing.s12),
                    action,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionToolbar extends StatelessWidget {
  const _ActionToolbar({
    this.onAddSessionTap,
    this.onPrintTap,
    this.onExportCsvTap,
    this.onAccountantExportTap,
  });

  final VoidCallback? onAddSessionTap;
  final VoidCallback? onPrintTap;
  final VoidCallback? onExportCsvTap;
  final VoidCallback? onAccountantExportTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppButton(
          label: 'Patient came for session',
          leadingIcon: Icons.person_add_alt_1_outlined,
          isFullWidth: true,
          onPressed: onAddSessionTap,
        ),
        const AppGap.s8(),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: <Widget>[
            AppButton(
              label: 'Print',
              leadingIcon: Icons.print_outlined,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: onPrintTap,
            ),
            AppButton(
              label: 'Excel (CSV)',
              leadingIcon: Icons.table_chart_outlined,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: onExportCsvTap,
            ),
            AppButton(
              label: 'Accountant export',
              leadingIcon: Icons.file_download_outlined,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: onAccountantExportTap,
            ),
          ],
        ),
      ],
    );
  }
}

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.entries,
    required this.currencySymbol,
    required this.showMoreDetails,
    this.footerSummary,
    this.footerTotal,
    this.onEntryTap,
    this.onUndoEntryTap,
  });

  final List<DayBookEntryItem> entries;
  final String currencySymbol;
  final bool showMoreDetails;
  final String? footerSummary;
  final num? footerTotal;
  final ValueChanged<DayBookEntryItem>? onEntryTap;
  final ValueChanged<DayBookEntryItem>? onUndoEntryTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ...List<Widget>.generate(entries.length, (index) {
            final entry = entries[index];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                InkWell(
                  onTap: onEntryTap != null ? () => onEntryTap!(entry) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: colors.canvas,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.border),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${entry.serialNumber}',
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    entry.patientName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        (textTheme.titleSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.brandPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                  ),
                                  if (entry.patientCode.isNotEmpty)
                                    Text(
                                      entry.patientCode,
                                      style: AppTextStyles.tabular(
                                        (textTheme.bodySmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textSecondary,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            if (entry.priceAmount != null)
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: MoneyText(
                                    amount: entry.priceAmount!,
                                    currencySymbol: currencySymbol,
                                    style:
                                        (textTheme.titleSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.w600,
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
                        const AppGap.s8(),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.s12,
                          runSpacing: 6,
                          children: <Widget>[
                            Wrap(
                              spacing: AppSpacing.s12,
                              runSpacing: 4,
                              children: <Widget>[
                                Text(
                                  'Sessions: ${entry.totalSessionsText?.isNotEmpty == true ? entry.totalSessionsText : '—'}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                                Text(
                                  'Attended: ${entry.attendedText?.isNotEmpty == true ? entry.attendedText : '—'}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                            if (entry.canUndo && onUndoEntryTap != null)
                              AppButton(
                                label: 'Undo',
                                variant: AppButtonVariant.secondary,
                                size: AppButtonSize.compact,
                                onPressed: () => onUndoEntryTap!(entry),
                              ),
                          ],
                        ),
                        if (showMoreDetails &&
                            entry.extraDetailsText != null &&
                            entry.extraDetailsText!.isNotEmpty) ...<Widget>[
                          const AppGap.s8(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colors.canvas,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: colors.border),
                            ),
                            child: Text(
                              entry.extraDetailsText!,
                              style: (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (index < entries.length - 1) const AppDivider(),
              ],
            );
          }),
          if ((footerSummary != null && footerSummary!.isNotEmpty) ||
              footerTotal != null) ...<Widget>[
            const AppDivider(),
            Container(
              color: colors.canvas,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      footerSummary ?? '',
                      style: AppTextStyles.tabular(
                        (textTheme.bodySmall ?? const TextStyle()).copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (footerTotal != null)
                    MoneyText(
                      amount: footerTotal!,
                      currencySymbol: currencySymbol,
                      style: (textTheme.titleSmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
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

class _CollectedByModeCard extends StatelessWidget {
  const _CollectedByModeCard({
    required this.items,
    required this.currencySymbol,
    this.totalCollected,
    this.duesCollected,
    this.duesCreated,
  });

  final List<DayBookModeTotalItem> items;
  final String currencySymbol;
  final num? totalCollected;
  final num? duesCollected;
  final num? duesCreated;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasTotals =
        totalCollected != null || duesCollected != null || duesCreated != null;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Collected by mode',
            style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Whole day. Paying from an advance is not new money and is left out.',
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const AppGap.s12(),
          if (items.isEmpty && !hasTotals)
            Text(
              'No collection data loaded.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
              ),
            )
          else ...<Widget>[
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DayBookAmountRow(
                  label: item.label,
                  amount: item.amount,
                  currencySymbol: currencySymbol,
                ),
              ),
            ),
            if (hasTotals) ...<Widget>[
              if (items.isNotEmpty) ...<Widget>[
                const AppGap.s4(),
                const AppDivider(),
                const AppGap.s8(),
              ],
              if (totalCollected != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: DayBookAmountRow(
                    label: 'Total collected',
                    amount: totalCollected!,
                    currencySymbol: currencySymbol,
                    emphasized: true,
                  ),
                ),
              if (duesCollected != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: DayBookAmountRow(
                    label: 'Dues collected (earlier bills)',
                    amount: duesCollected!,
                    currencySymbol: currencySymbol,
                  ),
                ),
              if (duesCreated != null)
                DayBookAmountRow(
                  label: 'Dues created today',
                  amount: duesCreated!,
                  currencySymbol: currencySymbol,
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ExpensesSummaryCard extends StatelessWidget {
  const _ExpensesSummaryCard({
    required this.expenses,
    required this.currencySymbol,
    this.onAddExpenseTap,
  });

  final List<DayBookExpenseItem> expenses;
  final String currencySymbol;
  final VoidCallback? onAddExpenseTap;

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
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Expenses',
                  style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onAddExpenseTap != null)
                AppButton(
                  label: 'Add',
                  size: AppButtonSize.compact,
                  variant: AppButtonVariant.secondary,
                  onPressed: onAddExpenseTap,
                ),
            ],
          ),
          const AppGap.s8(),
          if (expenses.isEmpty)
            Text(
              'No expenses on this day.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            ...List<Widget>.generate(expenses.length, (index) {
              final expense = expenses[index];
              return Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                expense.title,
                                style:
                                    (textTheme.bodyMedium ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                              ),
                              if (expense.category != null &&
                                  expense.category!.isNotEmpty)
                                Text(
                                  expense.category!,
                                  style:
                                      (textTheme.bodySmall ?? const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        MoneyText(
                          amount: expense.amount,
                          currencySymbol: currencySymbol,
                          style: (textTheme.bodyMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (index < expenses.length - 1) const AppDivider(),
                ],
              );
            }),
        ],
      ),
    );
  }
}
