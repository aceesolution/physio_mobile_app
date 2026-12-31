import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class StockPurchasesTab extends StatelessWidget {
  const StockPurchasesTab({
    required this.purchases,
    required this.onRefresh,
    this.searchController,
    this.onSearchChanged,
    this.onClearSearch,
    this.notFullyPaidOnly = false,
    this.onNotFullyPaidChanged,
    this.currencySymbol = 'Rs.',
    this.onNewPurchaseTap,
    this.onPurchaseTap,
    this.emptyTitle = 'No purchases yet',
    this.emptyMessage =
        'Enter supplier bills when goods arrive to increase stock levels.',
    super.key,
  });

  final List<StockPurchaseViewModel> purchases;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onClearSearch;
  final bool notFullyPaidOnly;
  final ValueChanged<bool>? onNotFullyPaidChanged;
  final String currencySymbol;
  final VoidCallback? onNewPurchaseTap;
  final ValueChanged<StockPurchaseViewModel>? onPurchaseTap;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final totalAmount = purchases.fold<num>(
      0,
      (sum, p) => sum + (p.totalAmount ?? 0),
    );
    final totalDue = purchases.fold<num>(
      0,
      (sum, p) => sum + ((p.dueAmount ?? 0) > 0 ? p.dueAmount! : 0),
    );

    return RefreshIndicator(
      color: colors.brandPrimary,
      backgroundColor: colors.surface,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s16,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        children: <Widget>[
          if (purchases.isNotEmpty) ...<Widget>[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: StockKpiTile(
                      title: s.totalPurchases,
                      icon: Icons.receipt_long_outlined,
                      tone: StatusTone.info,
                      amount: totalAmount,
                      currencySymbol: currencySymbol,
                      subtitle: s.countBills(purchases.length),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: StockKpiTile(
                      title: s.totalDue,
                      icon: Icons.schedule_rounded,
                      tone: totalDue > 0
                          ? StatusTone.warning
                          : StatusTone.success,
                      amount: totalDue,
                      currencySymbol: currencySymbol,
                      valueColor: totalDue > 0
                          ? colors.warning.text
                          : colors.success.text,
                      subtitle: totalDue > 0 ? s.unpaidBalance : s.allPaid,
                      subtitleColor: totalDue > 0
                          ? colors.warning.text
                          : colors.success.text,
                    ),
                  ),
                ],
              ),
            ),
            const AppGap.s16(),
          ],
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stack = constraints.maxWidth < 310 || textScale > 1.2;
                    final searchField = AppSearchField(
                      controller: searchController,
                      hintText: s.purchaseSearchHint,
                      clearTooltip: s.clearSearch,
                      onChanged: onSearchChanged,
                      onClear: onClearSearch,
                    );
                    final addButton = AppButton(
                      label: s.newPurchase,
                      leadingIcon: Icons.add_rounded,
                      isFullWidth: stack,
                      onPressed: onNewPurchaseTap,
                    );

                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          searchField,
                          const AppGap.s8(),
                          addButton,
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        Expanded(child: searchField),
                        const SizedBox(width: AppSpacing.s8),
                        addButton,
                      ],
                    );
                  },
                ),
                const AppGap.s8(),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onNotFullyPaidChanged != null
                      ? () => onNotFullyPaidChanged!(!notFullyPaidOnly)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: notFullyPaidOnly,
                            onChanged: onNotFullyPaidChanged != null
                                ? (value) =>
                                      onNotFullyPaidChanged!(value ?? false)
                                : null,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Flexible(
                          child: Text(
                            s.notFullyPaid,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s20(),
          StockSectionHeader(
            label: s.supplierBills,
            icon: Icons.receipt_long_outlined,
            tone: StatusTone.info,
            trailing: purchases.isNotEmpty
                ? Text(
                    '${purchases.length}',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: colors.textSubtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
          if (purchases.isEmpty)
            EmptyState(
              icon: Icons.receipt_long_outlined,
              title: emptyTitle == 'No purchases yet'
                  ? s.noPurchasesYet
                  : emptyTitle,
              message: emptyMessage.startsWith('Enter supplier bills')
                  ? s.noPurchasesMessage
                  : emptyMessage,
              actionLabel: onNewPurchaseTap != null ? s.newPurchase : null,
              onAction: onNewPurchaseTap,
            )
          else
            ...purchases.map((purchase) {
              final hasDue =
                  purchase.dueAmount != null && purchase.dueAmount! > 0;
              final paid =
                  purchase.isPaid ||
                  (purchase.dueAmount != null && purchase.dueAmount! <= 0);
              final accentTone = hasDue
                  ? StatusTone.warning
                  : paid
                  ? StatusTone.success
                  : StatusTone.neutral;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: StockAccentCard(
                  tone: accentTone,
                  onTap: onPurchaseTap != null
                      ? () => onPurchaseTap!(purchase)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s4,
                        children: <Widget>[
                          if (purchase.dateText.isNotEmpty)
                            StockMetaPill(
                              label: purchase.dateText,
                              icon: Icons.calendar_today_outlined,
                            ),
                          if (hasDue)
                            StatusBadge(
                              label: s.dueWithAmount(
                                '$currencySymbol ${purchase.dueAmount!.toStringAsFixed(0)}',
                              ),
                              tone: StatusTone.warning,
                            )
                          else if (paid)
                            StatusBadge(
                              label: s.paid,
                              tone: StatusTone.success,
                            ),
                        ],
                      ),
                      const AppGap.s8(),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              purchase.purchaseNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.tabular(
                                (textTheme.titleMedium ?? const TextStyle())
                                    .copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.2,
                                    ),
                              ),
                            ),
                          ),
                          if (purchase.totalAmount != null) ...<Widget>[
                            const SizedBox(width: AppSpacing.s8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: MoneyText(
                                  amount: purchase.totalAmount!,
                                  currencySymbol: currencySymbol,
                                  style: (textTheme.titleSmall ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ),
                          ],
                          if (onPurchaseTap != null) ...<Widget>[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: colors.textSubtle,
                            ),
                          ],
                        ],
                      ),
                      if (purchase.supplierName.isNotEmpty ||
                          purchase.supplierBillNo.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          <String>[
                            if (purchase.supplierName.isNotEmpty)
                              purchase.supplierName,
                            if (purchase.supplierBillNo.isNotEmpty)
                              'Bill ${purchase.supplierBillNo}',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabular(
                            (textTheme.bodySmall ?? const TextStyle()).copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
