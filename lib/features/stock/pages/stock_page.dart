import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import '../widgets/add_stock_item_sheet.dart';
import '../widgets/add_supplier_sheet.dart';
import '../widgets/new_purchase_sheet.dart';
import '../widgets/stock_items_tab.dart';
import '../widgets/stock_purchases_tab.dart';
import '../widgets/stock_suppliers_tab.dart';

export '../data/stock_view_models.dart';

/// Pure presentation Stock hub screen with three tabs:
/// `Stock`, `Purchases`, and `Suppliers`.
///
/// Zero static/mock records and zero API calls — all lists, dropdown options,
/// and callbacks are supplied by the caller.
class StockPage extends StatefulWidget {
  const StockPage({
    this.title = 'Stock',
    this.subtitle =
        "Braces, supports, tape and other items. Enter purchases when goods arrive; sell them on a patient's bill.",
    this.initialTab = StockTab.stock,
    this.items = const <StockItemViewModel>[],
    this.purchases = const <StockPurchaseViewModel>[],
    this.suppliers = const <StockSupplierViewModel>[],
    this.categoryOptions = const <AppDropdownOption<String>>[],
    this.taxOptions = const <AppDropdownOption<String>>[],
    this.supplierOptions = const <AppDropdownOption<String>>[],
    this.itemOptions = const <AppDropdownOption<String>>[],
    this.paymentModeOptions = const <AppDropdownOption<String>>[],
    this.lowStockOnly = false,
    this.lowStockCount,
    this.totalValueAtCost,
    this.notFullyPaidOnly = false,
    this.currencySymbol = 'Rs.',
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onItemSearchChanged,
    this.onLowStockOnlyChanged,
    this.onItemTap,
    this.onAddItemTap,
    this.onAddItemSubmit,
    this.onPurchaseSearchChanged,
    this.onNotFullyPaidChanged,
    this.onPurchaseTap,
    this.onNewPurchaseTap,
    this.onNewPurchaseSubmit,
    this.onPickPurchaseDate,
    this.onSupplierSearchChanged,
    this.onSupplierTap,
    this.onAddSupplierTap,
    this.onAddSupplierSubmit,
    super.key,
  });

  final String title;
  final String subtitle;
  final StockTab initialTab;
  final List<StockItemViewModel> items;
  final List<StockPurchaseViewModel> purchases;
  final List<StockSupplierViewModel> suppliers;
  final List<AppDropdownOption<String>> categoryOptions;
  final List<AppDropdownOption<String>> taxOptions;
  final List<AppDropdownOption<String>> supplierOptions;
  final List<AppDropdownOption<String>> itemOptions;
  final List<AppDropdownOption<String>> paymentModeOptions;
  final bool lowStockOnly;
  final int? lowStockCount;
  final num? totalValueAtCost;
  final bool notFullyPaidOnly;
  final String currencySymbol;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final ValueChanged<String>? onItemSearchChanged;
  final ValueChanged<bool>? onLowStockOnlyChanged;
  final ValueChanged<StockItemViewModel>? onItemTap;
  final VoidCallback? onAddItemTap;
  final ValueChanged<AddStockItemFormData>? onAddItemSubmit;
  final ValueChanged<String>? onPurchaseSearchChanged;
  final ValueChanged<bool>? onNotFullyPaidChanged;
  final ValueChanged<StockPurchaseViewModel>? onPurchaseTap;
  final VoidCallback? onNewPurchaseTap;
  final ValueChanged<NewPurchaseFormData>? onNewPurchaseSubmit;
  final Future<String?> Function(BuildContext context)? onPickPurchaseDate;
  final ValueChanged<String>? onSupplierSearchChanged;
  final ValueChanged<StockSupplierViewModel>? onSupplierTap;
  final VoidCallback? onAddSupplierTap;
  final ValueChanged<AddSupplierFormData>? onAddSupplierSubmit;

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final TextEditingController _itemSearchController = TextEditingController();
  final TextEditingController _purchaseSearchController =
      TextEditingController();
  final TextEditingController _supplierSearchController =
      TextEditingController();

  late bool _lowStockOnly;
  late bool _notFullyPaidOnly;
  late StockTab _activeTab;
  late final PageController _pageController;
  bool _animatingToTab = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _pageController = PageController(initialPage: widget.initialTab.index);
    _lowStockOnly = widget.lowStockOnly;
    _notFullyPaidOnly = widget.notFullyPaidOnly;
  }

  @override
  void didUpdateWidget(covariant StockPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lowStockOnly != widget.lowStockOnly) {
      _lowStockOnly = widget.lowStockOnly;
    }
    if (oldWidget.notFullyPaidOnly != widget.notFullyPaidOnly) {
      _notFullyPaidOnly = widget.notFullyPaidOnly;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _itemSearchController.dispose();
    _purchaseSearchController.dispose();
    _supplierSearchController.dispose();
    super.dispose();
  }

  Future<void> _animatePage(int index) async {
    _animatingToTab = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _animatingToTab = false;
    }
  }

  void _selectTab(StockTab tab) {
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
    if (_pageController.hasClients) {
      _animatePage(tab.index);
    }
  }

  void _handlePageChanged(int index) {
    if (_animatingToTab) return;
    final tab = StockTab.values[index];
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  Future<void> _openAddItemSheet() async {
    final result = await AddStockItemSheet.show(
      context,
      categoryOptions: widget.categoryOptions,
      taxOptions: widget.taxOptions,
      currencySymbol: widget.currencySymbol,
    );
    if (!mounted || result == null) return;
    widget.onAddItemSubmit?.call(result);
  }

  Future<void> _openNewPurchaseSheet() async {
    final result = await NewPurchaseSheet.show(
      context,
      supplierOptions: widget.supplierOptions,
      itemOptions: widget.itemOptions,
      paymentModeOptions: widget.paymentModeOptions,
      currencySymbol: widget.currencySymbol,
      onPickDate: widget.onPickPurchaseDate,
    );
    if (!mounted || result == null) return;
    widget.onNewPurchaseSubmit?.call(result);
  }

  Future<void> _openAddSupplierSheet() async {
    final result = await AddSupplierSheet.show(context);
    if (!mounted || result == null) return;
    widget.onAddSupplierSubmit?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final scrollableTabs = screenWidth < 360 || textScale > 1.15;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: widget.title == 'Stock' ? s.stockTitle : widget.title,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.s12,
                AppSpacing.pageMargin,
                AppSpacing.s8,
              ),
              child: Text(
                widget.subtitle.startsWith('Braces, supports, tape')
                    ? s.stockSubtitle
                    : widget.subtitle,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.s8,
              AppSpacing.pageMargin,
              AppSpacing.s8,
            ),
            child: AppSegmentedButton<StockTab>(
              isScrollable: scrollableTabs,
              selectedValue: _activeTab,
              onChanged: _selectTab,
              options: <AppSegmentOption<StockTab>>[
                AppSegmentOption<StockTab>(
                  value: StockTab.stock,
                  label: s.tabStock,
                ),
                AppSegmentOption<StockTab>(
                  value: StockTab.purchases,
                  label: s.tabPurchases,
                ),
                AppSegmentOption<StockTab>(
                  value: StockTab.suppliers,
                  label: s.tabSuppliers,
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.isLoading
                ? const SingleChildScrollView(
                    padding: EdgeInsets.all(AppSpacing.pageMargin),
                    child: Column(
                      children: <Widget>[
                        SkeletonBox(width: double.infinity, height: 48),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 120),
                        AppGap.s12(),
                        SkeletonBox(width: double.infinity, height: 120),
                      ],
                    ),
                  )
                : widget.errorMessage != null
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.pageMargin),
                    child: ErrorView(
                      title: s.couldNotLoadStock,
                      message: widget.errorMessage!,
                      retryLabel: s.retry,
                      onRetry: widget.onRetry,
                    ),
                  )
                : PageView(
                    controller: _pageController,
                    onPageChanged: _handlePageChanged,
                    children: <Widget>[
                      StockItemsTab(
                        items: widget.items,
                        searchController: _itemSearchController,
                        onSearchChanged: widget.onItemSearchChanged,
                        onClearSearch: () {
                          _itemSearchController.clear();
                          widget.onItemSearchChanged?.call('');
                        },
                        lowStockOnly: _lowStockOnly,
                        lowStockCount: widget.lowStockCount,
                        onLowStockOnlyChanged: (value) {
                          setState(() => _lowStockOnly = value);
                          widget.onLowStockOnlyChanged?.call(value);
                        },
                        totalValueAtCost: widget.totalValueAtCost,
                        currencySymbol: widget.currencySymbol,
                        onAddItemTap:
                            widget.onAddItemTap ?? _openAddItemSheet,
                        onItemTap: widget.onItemTap,
                        onRefresh: _handleRefresh,
                      ),
                      StockPurchasesTab(
                        purchases: widget.purchases,
                        searchController: _purchaseSearchController,
                        onSearchChanged: widget.onPurchaseSearchChanged,
                        onClearSearch: () {
                          _purchaseSearchController.clear();
                          widget.onPurchaseSearchChanged?.call('');
                        },
                        notFullyPaidOnly: _notFullyPaidOnly,
                        onNotFullyPaidChanged: (value) {
                          setState(() => _notFullyPaidOnly = value);
                          widget.onNotFullyPaidChanged?.call(value);
                        },
                        currencySymbol: widget.currencySymbol,
                        onNewPurchaseTap:
                            widget.onNewPurchaseTap ?? _openNewPurchaseSheet,
                        onPurchaseTap: widget.onPurchaseTap,
                        onRefresh: _handleRefresh,
                      ),
                      StockSuppliersTab(
                        suppliers: widget.suppliers,
                        searchController: _supplierSearchController,
                        onSearchChanged: widget.onSupplierSearchChanged,
                        onClearSearch: () {
                          _supplierSearchController.clear();
                          widget.onSupplierSearchChanged?.call('');
                        },
                        currencySymbol: widget.currencySymbol,
                        onAddSupplierTap:
                            widget.onAddSupplierTap ?? _openAddSupplierSheet,
                        onSupplierTap: widget.onSupplierTap,
                        onRefresh: _handleRefresh,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
