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
  });

  final int serialNumber;
  final String patientCode;
  final String patientName;
  final String? totalSessionsText;
  final String? attendedText;
  final num? priceAmount;
  final String? extraDetailsText;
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
    this.category,
    this.note,
  });

  final String title;
  final num amount;
  final String? category;
  final String? note;
}

enum DayBookTab { register, expenses, month }

class DayBookPage extends StatefulWidget {
  const DayBookPage({
    this.title = 'Day Book',
    this.currencySymbol = 'Rs.',
    this.initialTab = DayBookTab.register,
    this.selectedDateText,
    this.calendarSystemText,
    this.summaryDateText,
    this.summaryWeekdayText,
    this.summaryMetaText,
    this.isDayOpen,
    this.expectedDrawerCash,
    this.physioOptions = const <AppDropdownOption<String>>[],
    this.selectedPhysioId,
    this.modeOptions = const <AppDropdownOption<String>>[],
    this.selectedModeId,
    this.entries = const <DayBookEntryItem>[],
    this.registerFooterSummary,
    this.registerFooterTotal,
    this.collectedByMode = const <DayBookModeTotalItem>[],
    this.totalCollectedAmount,
    this.duesCollectedAmount,
    this.duesCreatedAmount,
    this.expenses = const <DayBookExpenseItem>[],
    this.monthContent,
    this.showMoreDetails = false,
    this.isLoading = false,
    this.errorMessage,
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
    this.onMoreDetailsChanged,
    this.onEntryTap,
    this.onRetry,
    this.onRefresh,
    super.key,
  });

  final String title;
  final String currencySymbol;
  final DayBookTab initialTab;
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
  final String? registerFooterSummary;
  final num? registerFooterTotal;
  final List<DayBookModeTotalItem> collectedByMode;
  final num? totalCollectedAmount;
  final num? duesCollectedAmount;
  final num? duesCreatedAmount;
  final List<DayBookExpenseItem> expenses;
  final Widget? monthContent;
  final bool showMoreDetails;
  final bool isLoading;
  final String? errorMessage;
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
  final ValueChanged<bool>? onMoreDetailsChanged;
  final ValueChanged<DayBookEntryItem>? onEntryTap;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  State<DayBookPage> createState() => _DayBookPageState();
}

class _DayBookPageState extends State<DayBookPage> {
  late DayBookTab _activeTab;
  late bool _moreDetails;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _moreDetails = widget.showMoreDetails;
  }

  @override
  void didUpdateWidget(covariant DayBookPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showMoreDetails != widget.showMoreDetails) {
      _moreDetails = widget.showMoreDetails;
    }
  }

  void _toggleMoreDetails(bool value) {
    setState(() => _moreDetails = value);
    widget.onMoreDetailsChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: widget.title),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: () async => widget.onRefresh?.call(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s32,
          ),
          children: <Widget>[
            AppSegmentedButton<DayBookTab>(
              selectedValue: _activeTab,
              onChanged: (tab) => setState(() => _activeTab = tab),
              options: const <AppSegmentOption<DayBookTab>>[
                AppSegmentOption<DayBookTab>(
                  value: DayBookTab.register,
                  label: 'Register',
                ),
                AppSegmentOption<DayBookTab>(
                  value: DayBookTab.expenses,
                  label: 'Expenses',
                ),
                AppSegmentOption<DayBookTab>(
                  value: DayBookTab.month,
                  label: 'Month',
                ),
              ],
            ),
            const AppGap.s16(),
            _ControlsCard(
              selectedDateText: widget.selectedDateText,
              calendarSystemText: widget.calendarSystemText,
              physioOptions: widget.physioOptions,
              selectedPhysioId: widget.selectedPhysioId,
              modeOptions: widget.modeOptions,
              selectedModeId: widget.selectedModeId,
              onPreviousDay: widget.onPreviousDay,
              onNextDay: widget.onNextDay,
              onDateTap: widget.onDateTap,
              onPhysioChanged: widget.onPhysioChanged,
              onModeChanged: widget.onModeChanged,
            ),
            const AppGap.s16(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: widget.isLoading
                  ? const Column(
                      key: ValueKey<String>('loading'),
                      children: <Widget>[
                        SkeletonBox(width: double.infinity, height: 72),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 140),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 120),
                      ],
                    )
                  : widget.errorMessage != null
                  ? ErrorView(
                      key: const ValueKey<String>('error'),
                      title: 'Could not load Day Book',
                      message: widget.errorMessage!,
                      retryLabel: 'Retry',
                      onRetry: widget.onRetry,
                    )
                  : KeyedSubtree(
                      key: ValueKey<DayBookTab>(_activeTab),
                      child: switch (_activeTab) {
                        DayBookTab.register => _buildRegisterTab(context),
                        DayBookTab.expenses => _buildExpensesTab(context),
                        DayBookTab.month => _buildMonthTab(context),
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterTab(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasSummary =
        (widget.summaryDateText != null &&
            widget.summaryDateText!.isNotEmpty) ||
        (widget.summaryMetaText != null && widget.summaryMetaText!.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ActionToolbar(
          onAddSessionTap: widget.onAddSessionTap,
          onPrintTap: widget.onPrintTap,
          onExportCsvTap: widget.onExportCsvTap,
          onAccountantExportTap: widget.onAccountantExportTap,
        ),
        if (hasSummary) ...<Widget>[
          const AppGap.s16(),
          _DaySummaryHeader(
            dateText: widget.summaryDateText,
            weekdayText: widget.summaryWeekdayText,
            metaText: widget.summaryMetaText,
          ),
        ],
        if (widget.isDayOpen != null ||
            widget.expectedDrawerCash != null ||
            widget.onCloseDayTap != null) ...<Widget>[
          const AppGap.s12(),
          _DrawerStatusCard(
            isDayOpen: widget.isDayOpen,
            expectedCash: widget.expectedDrawerCash,
            currencySymbol: widget.currencySymbol,
            onCloseDayTap: widget.onCloseDayTap,
          ),
        ],
        const AppGap.s20(),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'REGISTER',
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.7,
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => _toggleMoreDetails(!_moreDetails),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: _moreDetails,
                        onChanged: (value) =>
                            _toggleMoreDetails(value ?? false),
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
        if (widget.entries.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No entries on this day.',
            message: 'Recorded sessions and payments will appear here.',
          )
        else
          _RegisterCard(
            entries: widget.entries,
            currencySymbol: widget.currencySymbol,
            showMoreDetails: _moreDetails,
            footerSummary: widget.registerFooterSummary,
            footerTotal: widget.registerFooterTotal,
            onEntryTap: widget.onEntryTap,
          ),
        const AppGap.s16(),
        _CollectedByModeCard(
          items: widget.collectedByMode,
          currencySymbol: widget.currencySymbol,
          totalCollected: widget.totalCollectedAmount,
          duesCollected: widget.duesCollectedAmount,
          duesCreated: widget.duesCreatedAmount,
        ),
        const AppGap.s16(),
        _ExpensesSummaryCard(
          expenses: widget.expenses,
          currencySymbol: widget.currencySymbol,
          onAddExpenseTap: widget.onAddExpenseTap,
        ),
      ],
    );
  }

  Widget _buildExpensesTab(BuildContext context) {
    return _ExpensesSummaryCard(
      expenses: widget.expenses,
      currencySymbol: widget.currencySymbol,
      onAddExpenseTap: widget.onAddExpenseTap,
      expandEmptyState: true,
    );
  }

  Widget _buildMonthTab(BuildContext context) {
    if (widget.monthContent != null) {
      return widget.monthContent!;
    }
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.s16),
      child: EmptyState(
        icon: Icons.calendar_view_month_outlined,
        title: 'No monthly summary yet',
        message: 'Monthly Day Book totals will appear here once loaded.',
      ),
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
              _StepIconButton(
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
                            Container(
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
                                style:
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textSecondary,
                                          fontWeight: FontWeight.w600,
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
              _StepIconButton(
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

class _StepIconButton extends StatelessWidget {
  const _StepIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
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

class _DaySummaryHeader extends StatelessWidget {
  const _DaySummaryHeader({this.dateText, this.weekdayText, this.metaText});

  final String? dateText;
  final String? weekdayText;
  final String? metaText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (dateText != null && dateText!.isNotEmpty)
            Text.rich(
              TextSpan(
                text: dateText,
                style: AppTextStyles.tabular(
                  (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                children: <InlineSpan>[
                  if (weekdayText != null && weekdayText!.isNotEmpty)
                    TextSpan(
                      text: ' · $weekdayText',
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                ],
              ),
            ),
          if (metaText != null && metaText!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              metaText!,
              style: AppTextStyles.tabular(
                (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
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

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.entries,
    required this.currencySymbol,
    required this.showMoreDetails,
    this.footerSummary,
    this.footerTotal,
    this.onEntryTap,
  });

  final List<DayBookEntryItem> entries;
  final String currencySymbol;
  final bool showMoreDetails;
  final String? footerSummary;
  final num? footerTotal;
  final ValueChanged<DayBookEntryItem>? onEntryTap;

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
                              MoneyText(
                                amount: entry.priceAmount!,
                                currencySymbol: currencySymbol,
                                style:
                                    (textTheme.titleSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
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
                child: _AmountRow(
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
                  child: _AmountRow(
                    label: 'Total collected',
                    amount: totalCollected!,
                    currencySymbol: currencySymbol,
                    emphasized: true,
                  ),
                ),
              if (duesCollected != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _AmountRow(
                    label: 'Dues collected (earlier bills)',
                    amount: duesCollected!,
                    currencySymbol: currencySymbol,
                  ),
                ),
              if (duesCreated != null)
                _AmountRow(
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

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    required this.currencySymbol,
    this.emphasized = false,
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

class _ExpensesSummaryCard extends StatelessWidget {
  const _ExpensesSummaryCard({
    required this.expenses,
    required this.currencySymbol,
    this.onAddExpenseTap,
    this.expandEmptyState = false,
  });

  final List<DayBookExpenseItem> expenses;
  final String currencySymbol;
  final VoidCallback? onAddExpenseTap;
  final bool expandEmptyState;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (expandEmptyState && expenses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s16),
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'No expenses on this day.',
          message: 'Recorded clinic expenses for the day will appear here.',
          actionLabel: onAddExpenseTap != null ? 'Add expense' : null,
          onAction: onAddExpenseTap,
        ),
      );
    }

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
