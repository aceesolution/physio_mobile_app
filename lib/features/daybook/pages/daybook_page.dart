import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/daybook_expenses_tab.dart';
import '../widgets/daybook_month_tab.dart';
import '../widgets/daybook_register_tab.dart';
import '../widgets/daybook_shared_widgets.dart';

export '../widgets/daybook_shared_widgets.dart'
    show
        DayBookEntryItem,
        DayBookExpenseItem,
        DayBookModeTotalItem,
        DayBookMonthDayItem,
        DayBookTab;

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
    this.registerPatientsText,
    this.registerExpensesAmount,
    this.registerExpenses,
    this.expenses = const <DayBookExpenseItem>[],
    this.expenseFromDateText,
    this.expenseToDateText,
    this.expenseCalendarSystemText,
    this.expenseCategoryOptions = const <AppDropdownOption<String>>[],
    this.selectedExpenseCategoryId,
    this.expensesFooterSummary,
    this.expensesFooterTotal,
    this.monthOptions = const <AppDropdownOption<String>>[],
    this.selectedMonthId,
    this.yearOptions = const <AppDropdownOption<String>>[],
    this.selectedYearId,
    this.monthHeadingText,
    this.monthVisitsText,
    this.monthBilledAmount,
    this.monthCollectedAmount,
    this.monthExpensesAmount,
    this.monthNetAmount,
    this.monthDays = const <DayBookMonthDayItem>[],
    this.monthExpensesByCategory = const <DayBookModeTotalItem>[],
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
    this.onExpenseFromDateTap,
    this.onExpenseToDateTap,
    this.onExpenseCategoryChanged,
    this.onCategoriesTap,
    this.onAddExpenseTap,
    this.onEditExpenseTap,
    this.onRemoveExpenseTap,
    this.onMonthChanged,
    this.onYearChanged,
    this.onMoreDetailsChanged,
    this.onEntryTap,
    this.onUndoEntryTap,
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
  final String? registerPatientsText;
  final num? registerExpensesAmount;
  final List<DayBookExpenseItem>? registerExpenses;
  final List<DayBookExpenseItem> expenses;
  final String? expenseFromDateText;
  final String? expenseToDateText;
  final String? expenseCalendarSystemText;
  final List<AppDropdownOption<String>> expenseCategoryOptions;
  final String? selectedExpenseCategoryId;
  final String? expensesFooterSummary;
  final num? expensesFooterTotal;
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
  final VoidCallback? onExpenseFromDateTap;
  final VoidCallback? onExpenseToDateTap;
  final ValueChanged<String?>? onExpenseCategoryChanged;
  final VoidCallback? onCategoriesTap;
  final VoidCallback? onAddExpenseTap;
  final ValueChanged<DayBookExpenseItem>? onEditExpenseTap;
  final ValueChanged<DayBookExpenseItem>? onRemoveExpenseTap;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;
  final ValueChanged<bool>? onMoreDetailsChanged;
  final ValueChanged<DayBookEntryItem>? onEntryTap;
  final ValueChanged<DayBookEntryItem>? onUndoEntryTap;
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
                        DayBookTab.register => DayBookRegisterTab(
                          currencySymbol: widget.currencySymbol,
                          selectedDateText: widget.selectedDateText,
                          calendarSystemText: widget.calendarSystemText,
                          summaryDateText: widget.summaryDateText,
                          summaryWeekdayText: widget.summaryWeekdayText,
                          summaryMetaText: widget.summaryMetaText,
                          isDayOpen: widget.isDayOpen,
                          expectedDrawerCash: widget.expectedDrawerCash,
                          physioOptions: widget.physioOptions,
                          selectedPhysioId: widget.selectedPhysioId,
                          modeOptions: widget.modeOptions,
                          selectedModeId: widget.selectedModeId,
                          entries: widget.entries,
                          registerPatientsText: widget.registerPatientsText,
                          registerExpensesAmount: widget.registerExpensesAmount,
                          registerFooterSummary: widget.registerFooterSummary,
                          registerFooterTotal: widget.registerFooterTotal,
                          collectedByMode: widget.collectedByMode,
                          totalCollectedAmount: widget.totalCollectedAmount,
                          duesCollectedAmount: widget.duesCollectedAmount,
                          duesCreatedAmount: widget.duesCreatedAmount,
                          expenses: widget.registerExpenses ?? widget.expenses,
                          moreDetails: _moreDetails,
                          onToggleMoreDetails: _toggleMoreDetails,
                          onPreviousDay: widget.onPreviousDay,
                          onNextDay: widget.onNextDay,
                          onDateTap: widget.onDateTap,
                          onPhysioChanged: widget.onPhysioChanged,
                          onModeChanged: widget.onModeChanged,
                          onAddSessionTap: widget.onAddSessionTap,
                          onPrintTap: widget.onPrintTap,
                          onExportCsvTap: widget.onExportCsvTap,
                          onAccountantExportTap: widget.onAccountantExportTap,
                          onCloseDayTap: widget.onCloseDayTap,
                          onAddExpenseTap: widget.onAddExpenseTap,
                          onEntryTap: widget.onEntryTap,
                          onUndoEntryTap: widget.onUndoEntryTap,
                        ),
                        DayBookTab.expenses => DayBookExpensesTab(
                          currencySymbol: widget.currencySymbol,
                          expenses: widget.expenses,
                          fromDateText: widget.expenseFromDateText,
                          toDateText: widget.expenseToDateText,
                          calendarSystemText: widget.expenseCalendarSystemText,
                          categoryOptions: widget.expenseCategoryOptions,
                          selectedCategoryId: widget.selectedExpenseCategoryId,
                          footerSummary: widget.expensesFooterSummary,
                          footerTotal: widget.expensesFooterTotal,
                          onFromDateTap: widget.onExpenseFromDateTap,
                          onToDateTap: widget.onExpenseToDateTap,
                          onCategoryChanged: widget.onExpenseCategoryChanged,
                          onCategoriesTap: widget.onCategoriesTap,
                          onAddExpenseTap: widget.onAddExpenseTap,
                          onEditExpenseTap: widget.onEditExpenseTap,
                          onRemoveExpenseTap: widget.onRemoveExpenseTap,
                        ),
                        DayBookTab.month => DayBookMonthTab(
                          currencySymbol: widget.currencySymbol,
                          monthOptions: widget.monthOptions,
                          selectedMonthId: widget.selectedMonthId,
                          yearOptions: widget.yearOptions,
                          selectedYearId: widget.selectedYearId,
                          monthHeadingText: widget.monthHeadingText,
                          monthVisitsText: widget.monthVisitsText,
                          monthBilledAmount: widget.monthBilledAmount,
                          monthCollectedAmount: widget.monthCollectedAmount,
                          monthExpensesAmount: widget.monthExpensesAmount,
                          monthNetAmount: widget.monthNetAmount,
                          monthDays: widget.monthDays,
                          monthExpensesByCategory:
                              widget.monthExpensesByCategory,
                          monthContent: widget.monthContent,
                          onMonthChanged: widget.onMonthChanged,
                          onYearChanged: widget.onYearChanged,
                        ),
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
