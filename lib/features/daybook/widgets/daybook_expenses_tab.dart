import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import 'daybook_shared_widgets.dart';

class DayBookExpensesTab extends StatelessWidget {
  const DayBookExpensesTab({
    required this.currencySymbol,
    required this.expenses,
    required this.categoryOptions,
    this.fromDateText,
    this.toDateText,
    this.calendarSystemText,
    this.selectedCategoryId,
    this.footerSummary,
    this.footerTotal,
    this.onFromDateTap,
    this.onToDateTap,
    this.onCategoryChanged,
    this.onCategoriesTap,
    this.onAddExpenseTap,
    this.onEditExpenseTap,
    this.onRemoveExpenseTap,
    super.key,
  });

  final String currencySymbol;
  final List<DayBookExpenseItem> expenses;
  final String? fromDateText;
  final String? toDateText;
  final String? calendarSystemText;
  final List<AppDropdownOption<String>> categoryOptions;
  final String? selectedCategoryId;
  final String? footerSummary;
  final num? footerTotal;
  final VoidCallback? onFromDateTap;
  final VoidCallback? onToDateTap;
  final ValueChanged<String?>? onCategoryChanged;
  final VoidCallback? onCategoriesTap;
  final VoidCallback? onAddExpenseTap;
  final ValueChanged<DayBookExpenseItem>? onEditExpenseTap;
  final ValueChanged<DayBookExpenseItem>? onRemoveExpenseTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ExpensesFilterCard(
          fromDateText: fromDateText,
          toDateText: toDateText,
          calendarSystemText: calendarSystemText,
          categoryOptions: categoryOptions,
          selectedCategoryId: selectedCategoryId,
          onFromDateTap: onFromDateTap,
          onToDateTap: onToDateTap,
          onCategoryChanged: onCategoryChanged,
        ),
        const AppGap.s12(),
        if (onCategoriesTap != null)
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 290 || textScale > 1.2;
              final addBtn = AppButton(
                label: 'Add expense',
                leadingIcon: Icons.add_rounded,
                isFullWidth: true,
                onPressed: onAddExpenseTap,
              );
              final categoriesBtn = AppButton(
                label: 'Categories',
                leadingIcon: Icons.label_outline_rounded,
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: onCategoriesTap,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    addBtn,
                    const AppGap.s8(),
                    categoriesBtn,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: categoriesBtn),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: addBtn),
                ],
              );
            },
          )
        else
          AppButton(
            label: 'Add expense',
            leadingIcon: Icons.add_rounded,
            isFullWidth: true,
            onPressed: onAddExpenseTap,
          ),
        const AppGap.s24(),
        const DayBookSectionBadgeHeader(
          label: 'Expenses',
          icon: Icons.account_balance_wallet_outlined,
          tone: StatusTone.warning,
        ),
        const AppGap.s8(),
        if (expenses.isEmpty)
          const EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: 'No expenses found.',
            message: 'Recorded clinic expenses will appear here.',
          )
        else
          _ExpensesListCard(
            expenses: expenses,
            currencySymbol: currencySymbol,
            footerSummary: footerSummary,
            footerTotal: footerTotal,
            onEditExpenseTap: onEditExpenseTap,
            onRemoveExpenseTap: onRemoveExpenseTap,
          ),
      ],
    );
  }
}

class _ExpensesFilterCard extends StatelessWidget {
  const _ExpensesFilterCard({
    required this.categoryOptions,
    this.fromDateText,
    this.toDateText,
    this.calendarSystemText,
    this.selectedCategoryId,
    this.onFromDateTap,
    this.onToDateTap,
    this.onCategoryChanged,
  });

  final String? fromDateText;
  final String? toDateText;
  final String? calendarSystemText;
  final List<AppDropdownOption<String>> categoryOptions;
  final String? selectedCategoryId;
  final VoidCallback? onFromDateTap;
  final VoidCallback? onToDateTap;
  final ValueChanged<String?>? onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final fromField = AppDateFieldShell(
      label: 'From',
      valueText: fromDateText,
      secondaryText: calendarSystemText,
      hintText: 'Select date',
      leadingIcon: Icons.calendar_today_outlined,
      onTap: onFromDateTap ?? () {},
    );
    final toField = AppDateFieldShell(
      label: 'To',
      valueText: toDateText,
      secondaryText: calendarSystemText,
      hintText: 'Select date',
      leadingIcon: Icons.calendar_today_outlined,
      onTap: onToDateTap ?? () {},
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              if (constraints.maxWidth < 290 || textScale > 1.2) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[fromField, const AppGap.s12(), toField],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: fromField),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: toField),
                ],
              );
            },
          ),
          const AppGap.s12(),
          AppDropdownField<String>(
            label: 'Category',
            hintText: 'All categories',
            enabled: categoryOptions.isNotEmpty && onCategoryChanged != null,
            value: selectedCategoryId,
            options: categoryOptions,
            onChanged: onCategoryChanged,
          ),
        ],
      ),
    );
  }
}

class _ExpensesListCard extends StatelessWidget {
  const _ExpensesListCard({
    required this.expenses,
    required this.currencySymbol,
    this.footerSummary,
    this.footerTotal,
    this.onEditExpenseTap,
    this.onRemoveExpenseTap,
  });

  final List<DayBookExpenseItem> expenses;
  final String currencySymbol;
  final String? footerSummary;
  final num? footerTotal;
  final ValueChanged<DayBookExpenseItem>? onEditExpenseTap;
  final ValueChanged<DayBookExpenseItem>? onRemoveExpenseTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final summaryLabel =
        (footerSummary != null && footerSummary!.trim().isNotEmpty)
        ? footerSummary!.trim()
        : '${expenses.length} ${expenses.length == 1 ? 'expense' : 'expenses'}';

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ...List<Widget>.generate(expenses.length, (index) {
            final expense = expenses[index];
            final paidMeta = <String>[
              if (expense.paidTo != null && expense.paidTo!.isNotEmpty)
                expense.paidTo!,
              if (expense.referenceNo != null &&
                  expense.referenceNo!.isNotEmpty)
                expense.referenceNo!,
            ].join(' · ');

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s4,
                        children: <Widget>[
                          if (expense.dateText != null &&
                              expense.dateText!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.canvas,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: colors.border),
                              ),
                              child: Text(
                                expense.dateText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                          MoneyText(
                            amount: expense.amount,
                            currencySymbol: currencySymbol,
                            style: (textTheme.titleSmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      const AppGap.s8(),
                      Text(
                        expense.category?.isNotEmpty == true
                            ? expense.category!
                            : expense.title,
                        style: (textTheme.titleSmall ?? const TextStyle())
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (expense.note != null &&
                          expense.note!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          expense.note!,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        ),
                      ] else if (expense.category?.isNotEmpty == true &&
                          expense.title.isNotEmpty &&
                          expense.title != expense.category) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          expense.title,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        ),
                      ],
                      if (paidMeta.isNotEmpty ||
                          (expense.modeLabel != null &&
                              expense.modeLabel!.isNotEmpty)) ...<Widget>[
                        const AppGap.s8(),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            if (paidMeta.isNotEmpty)
                              Text(
                                'Paid to: $paidMeta',
                                style: AppTextStyles.tabular(
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                            if (expense.modeLabel != null &&
                                expense.modeLabel!.isNotEmpty)
                              StatusBadge(
                                label: expense.modeLabel!,
                                tone: StatusTone.neutral,
                              ),
                          ],
                        ),
                      ],
                      if (onEditExpenseTap != null ||
                          onRemoveExpenseTap != null) ...<Widget>[
                        const AppGap.s8(),
                        const AppDivider(),
                        const AppGap.s8(),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: <Widget>[
                            if (onEditExpenseTap != null)
                              AppButton(
                                label: 'Edit',
                                leadingIcon: Icons.edit_outlined,
                                variant: AppButtonVariant.secondary,
                                size: AppButtonSize.compact,
                                onPressed: () => onEditExpenseTap!(expense),
                              ),
                            if (onRemoveExpenseTap != null)
                              AppButton(
                                label: 'Remove',
                                leadingIcon: Icons.delete_outline_rounded,
                                variant: AppButtonVariant.dangerOutline,
                                size: AppButtonSize.compact,
                                onPressed: () => onRemoveExpenseTap!(expense),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (index < expenses.length - 1) const AppDivider(),
              ],
            );
          }),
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
                    summaryLabel,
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
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
