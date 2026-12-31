import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class StockSuppliersTab extends StatelessWidget {
  const StockSuppliersTab({
    required this.suppliers,
    required this.onRefresh,
    this.searchController,
    this.onSearchChanged,
    this.onClearSearch,
    this.currencySymbol = 'Rs.',
    this.onAddSupplierTap,
    this.onSupplierTap,
    this.emptyTitle = 'No suppliers yet',
    this.emptyMessage =
        'Add vendors you buy stock items from to track bills and dues.',
    super.key,
  });

  final List<StockSupplierViewModel> suppliers;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onClearSearch;
  final String currencySymbol;
  final VoidCallback? onAddSupplierTap;
  final ValueChanged<StockSupplierViewModel>? onSupplierTap;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final netDue = suppliers.fold<num>(0, (sum, s) => sum + (s.dueAmount ?? 0));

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
          if (suppliers.isNotEmpty) ...<Widget>[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: StockKpiTile(
                      title: s.suppliers,
                      icon: Icons.storefront_outlined,
                      tone: StatusTone.info,
                      valueText: '${suppliers.length}',
                      subtitle: s.activeVendors,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: StockKpiTile(
                      title: netDue < 0 ? s.netCredit : s.netDue,
                      icon: netDue < 0
                          ? Icons.check_circle_outline_rounded
                          : Icons.account_balance_wallet_outlined,
                      tone: netDue > 0
                          ? StatusTone.warning
                          : netDue < 0
                          ? StatusTone.success
                          : StatusTone.neutral,
                      amount: netDue.abs(),
                      currencySymbol: currencySymbol,
                      valueColor: netDue > 0
                          ? colors.warning.text
                          : netDue < 0
                          ? colors.success.text
                          : colors.textPrimary,
                      subtitle: netDue > 0
                          ? s.payable
                          : netDue < 0
                          ? s.supplierCredit
                          : s.kpiAllSettled,
                      subtitleColor: netDue > 0
                          ? colors.warning.text
                          : netDue < 0
                          ? colors.success.text
                          : colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const AppGap.s16(),
          ],
          AppCard(
            dense: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final stack = constraints.maxWidth < 310 || textScale > 1.2;
                final searchField = AppSearchField(
                  controller: searchController,
                  hintText: s.supplierSearchHint,
                  clearTooltip: s.clearSearch,
                  onChanged: onSearchChanged,
                  onClear: onClearSearch,
                );
                final addButton = AppButton(
                  label: s.addSupplier,
                  leadingIcon: Icons.add_rounded,
                  isFullWidth: stack,
                  onPressed: onAddSupplierTap,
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
          ),
          const AppGap.s20(),
          StockSectionHeader(
            label: s.suppliersDirectory,
            icon: Icons.storefront_outlined,
            tone: StatusTone.info,
            trailing: suppliers.isNotEmpty
                ? Text(
                    '${suppliers.length}',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: colors.textSubtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : null,
          ),
          if (suppliers.isEmpty)
            EmptyState(
              icon: Icons.storefront_outlined,
              title: emptyTitle == 'No suppliers yet'
                  ? s.noSuppliersYet
                  : emptyTitle,
              message: emptyMessage.startsWith('Add vendors you buy')
                  ? s.noSuppliersMessage
                  : emptyMessage,
              actionLabel: onAddSupplierTap != null ? s.addSupplier : null,
              onAction: onAddSupplierTap,
            )
          else
            ...suppliers.map((supplier) {
              final hasDue =
                  supplier.dueAmount != null && supplier.dueAmount! > 0;
              final hasCredit =
                  supplier.dueAmount != null && supplier.dueAmount! < 0;
              final accentTone = hasDue
                  ? StatusTone.warning
                  : hasCredit
                  ? StatusTone.success
                  : StatusTone.neutral;
              final metaParts = <String>[
                if (supplier.phone.isNotEmpty) supplier.phone,
                if (supplier.pan.isNotEmpty) 'PAN ${supplier.pan}',
                if (supplier.address.isNotEmpty) supplier.address,
              ].join(' · ');

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: StockAccentCard(
                  tone: accentTone,
                  onTap: onSupplierTap != null
                      ? () => onSupplierTap!(supplier)
                      : null,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1);
                      final stack =
                          constraints.maxWidth < 260 || textScale > 1.25;

                      final info = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            supplier.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.titleMedium ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          if (metaParts.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 4),
                            Text(
                              metaParts,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.tabular(
                                (textTheme.bodySmall ?? const TextStyle())
                                    .copyWith(color: colors.textSecondary),
                              ),
                            ),
                          ],
                        ],
                      );

                      final dueWidget = hasDue
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  '${s.due} ',
                                  style: (textTheme.labelSmall ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.warning.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MoneyText(
                                      amount: supplier.dueAmount!,
                                      currencySymbol: currencySymbol,
                                      style: (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.warning.text,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : hasCredit
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  '${s.credit} ',
                                  style: (textTheme.labelSmall ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.success.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MoneyText(
                                      amount: supplier.dueAmount!.abs(),
                                      currencySymbol: currencySymbol,
                                      style: (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.success.text,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              s.nothingDue,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            );

                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            info,
                            const SizedBox(height: 8),
                            const AppDivider(),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Flexible(child: dueWidget),
                                if (onSupplierTap != null)
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: colors.textSubtle,
                                  ),
                              ],
                            ),
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(child: info),
                          const SizedBox(width: AppSpacing.s12),
                          Flexible(child: dueWidget),
                          if (onSupplierTap != null) ...<Widget>[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: colors.textSubtle,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
