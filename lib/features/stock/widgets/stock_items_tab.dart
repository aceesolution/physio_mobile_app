import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class StockItemsTab extends StatelessWidget {
  const StockItemsTab({
    required this.items,
    required this.onRefresh,
    this.searchController,
    this.onSearchChanged,
    this.onClearSearch,
    this.lowStockOnly = false,
    this.lowStockCount,
    this.onLowStockOnlyChanged,
    this.totalValueAtCost,
    this.currencySymbol = 'Rs.',
    this.onAddItemTap,
    this.onItemTap,
    this.emptyTitle = 'No stock items yet',
    this.emptyMessage =
        'Add braces, supports, tape and other items to track quantities and value.',
    super.key,
  });

  final List<StockItemViewModel> items;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onClearSearch;
  final bool lowStockOnly;
  final int? lowStockCount;
  final ValueChanged<bool>? onLowStockOnlyChanged;
  final num? totalValueAtCost;
  final String currencySymbol;
  final VoidCallback? onAddItemTap;
  final ValueChanged<StockItemViewModel>? onItemTap;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final lowCount = lowStockCount ?? items.where((i) => i.isLowStock).length;
    final hasKpis = totalValueAtCost != null || items.isNotEmpty;
    final lowLabel = lowStockCount != null
        ? '${s.lowStockOnly} ($lowStockCount)'
        : s.lowStockOnly;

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
          if (hasKpis) ...<Widget>[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: StockKpiTile(
                      title: s.stockValue,
                      icon: Icons.account_balance_wallet_outlined,
                      tone: StatusTone.success,
                      amount: totalValueAtCost,
                      valueText: totalValueAtCost == null ? '—' : null,
                      currencySymbol: currencySymbol,
                      subtitle: s.itemsShown(items.length),
                      subtitleColor: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: StockKpiTile(
                      title: s.lowStock,
                      icon: Icons.warning_amber_rounded,
                      tone: lowCount > 0
                          ? StatusTone.danger
                          : StatusTone.success,
                      valueText: '$lowCount',
                      valueColor: lowCount > 0
                          ? colors.danger.text
                          : colors.success.text,
                      subtitle: lowCount > 0 ? s.needsReorder : s.allStocked,
                      subtitleColor: lowCount > 0
                          ? colors.danger.text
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
                      hintText: s.stockItemSearchHint,
                      clearTooltip: s.clearSearch,
                      onChanged: onSearchChanged,
                      onClear: onClearSearch,
                    );
                    final addButton = AppButton(
                      label: s.addItem,
                      leadingIcon: Icons.add_rounded,
                      isFullWidth: stack,
                      onPressed: onAddItemTap,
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
                  onTap: onLowStockOnlyChanged != null
                      ? () => onLowStockOnlyChanged!(!lowStockOnly)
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
                            value: lowStockOnly,
                            onChanged: onLowStockOnlyChanged != null
                                ? (value) =>
                                      onLowStockOnlyChanged!(value ?? false)
                                : null,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Flexible(
                          child: Text(
                            lowLabel,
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
            label: s.inventoryItems,
            icon: Icons.inventory_2_outlined,
            tone: StatusTone.info,
            trailing: items.isNotEmpty
                ? Text(
                    '${items.length}',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: colors.textSubtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.inventory_2_outlined,
              title: emptyTitle == 'No stock items yet'
                  ? s.noStockItemsYet
                  : emptyTitle,
              message: emptyMessage.startsWith('Add braces, supports')
                  ? s.noStockItemsMessage
                  : emptyMessage,
              actionLabel: onAddItemTap != null ? s.addItem : null,
              onAction: onAddItemTap,
            )
          else ...<Widget>[
            ...items.map((item) {
              final qtyParts = <String>[
                if (item.quantityText.isNotEmpty) item.quantityText,
                if (item.unit.isNotEmpty) item.unit,
              ].join(' ');

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: StockAccentCard(
                  tone: item.isLowStock
                      ? StatusTone.danger
                      : StatusTone.neutral,
                  onTap: onItemTap != null ? () => onItemTap!(item) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s4,
                        children: <Widget>[
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: <Widget>[
                              if (item.categoryName.isNotEmpty)
                                StockMetaPill(label: item.categoryName),
                              if (item.sku.isNotEmpty)
                                StockMetaPill(
                                  label: item.sku,
                                  icon: Icons.qr_code_2_rounded,
                                ),
                            ],
                          ),
                          if (item.isLowStock)
                            StatusBadge(
                              label: s.lowLabel,
                              tone: StatusTone.danger,
                            )
                          else if (qtyParts.isNotEmpty)
                            Text(
                              qtyParts,
                              style: AppTextStyles.tabular(
                                (textTheme.titleSmall ?? const TextStyle())
                                    .copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      const AppGap.s8(),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.titleMedium ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                  ),
                            ),
                          ),
                          if (item.isLowStock && qtyParts.isNotEmpty) ...<Widget>[
                            const SizedBox(width: AppSpacing.s8),
                            Text(
                              qtyParts,
                              style: AppTextStyles.tabular(
                                (textTheme.titleSmall ?? const TextStyle())
                                    .copyWith(
                                      color: colors.danger.text,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                          if (onItemTap != null) ...<Widget>[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: colors.textSubtle,
                            ),
                          ],
                        ],
                      ),
                      const AppGap.s8(),
                      const AppDivider(),
                      const AppGap.s8(),
                      Wrap(
                        spacing: AppSpacing.s16,
                        runSpacing: AppSpacing.s4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (item.reorderAtText.isNotEmpty)
                            _StockStatPair(
                              label: s.reorderAt,
                              value: item.reorderAtText,
                            ),
                          if (item.salePrice != null)
                            _StockMoneyPair(
                              label: s.salePrice,
                              amount: item.salePrice!,
                              currencySymbol: currencySymbol,
                            ),
                          if (item.valueCost != null)
                            _StockMoneyPair(
                              label: s.valueCost,
                              amount: item.valueCost!,
                              currencySymbol: currencySymbol,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (totalValueAtCost != null)
              AppCard(
                dense: true,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: <Widget>[
                    Text(
                      s.stockValueAtAvgCost,
                      style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: MoneyText(
                        amount: totalValueAtCost!,
                        currencySymbol: currencySymbol,
                        style: (textTheme.titleSmall ?? const TextStyle())
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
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

class _StockStatPair extends StatelessWidget {
  const _StockStatPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$label: ',
          style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
            color: colors.textSubtle,
          ),
        ),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.tabular(
              (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StockMoneyPair extends StatelessWidget {
  const _StockMoneyPair({
    required this.label,
    required this.amount,
    required this.currencySymbol,
  });

  final String label;
  final num amount;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$label: ',
          style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
            color: colors.textSubtle,
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              amount: amount,
              currencySymbol: currencySymbol,
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
