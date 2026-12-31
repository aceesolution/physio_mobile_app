import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_api_service.dart';
import '../data/stock_model.dart';
import '../pages/stock_page.dart';
import 'add_stock_item_sheet.dart';
import 'add_supplier_sheet.dart';
import 'new_purchase_sheet.dart';
import 'stock_item_detail_sheet.dart';
import 'stock_purchase_detail_sheet.dart';
import 'stock_supplier_detail_sheet.dart';

class StockHost extends StatefulWidget {
  const StockHost({this.apiService, this.branchId, super.key});

  final StockApiService? apiService;
  final String? branchId;

  @override
  State<StockHost> createState() => _StockHostState();
}

class _StockHostState extends State<StockHost> {
  static const List<AppDropdownOption<String>> _kTaxOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'vat13', label: 'VAT 13%'),
        AppDropdownOption<String>(value: 'exempt', label: 'Exempt'),
        AppDropdownOption<String>(value: 'zero', label: '0% (Zero-rated)'),
      ];

  static const List<AppDropdownOption<String>> _kPaymentModeOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'cash', label: 'Cash'),
        AppDropdownOption<String>(value: 'esewa', label: 'eSewa'),
        AppDropdownOption<String>(value: 'khalti', label: 'Khalti'),
        AppDropdownOption<String>(value: 'fonepay', label: 'Fonepay'),
        AppDropdownOption<String>(value: 'bank', label: 'Bank'),
        AppDropdownOption<String>(value: 'card', label: 'Card'),
      ];

  late final StockApiService _apiService;
  final Debouncer _searchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );
  final Debouncer _purchaseSearchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );
  final Debouncer _supplierSearchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 300),
  );

  StockResponseModel? _stock;
  List<StockCategoryModel> _categories = const <StockCategoryModel>[];
  List<StockItemModel> _activeItems = const <StockItemModel>[];
  List<StockPurchaseModel> _purchases = const <StockPurchaseModel>[];
  List<StockSupplierModel> _suppliers = const <StockSupplierModel>[];
  String _searchQuery = '';
  String _purchaseSearchQuery = '';
  String _supplierSearchQuery = '';
  bool _lowStockOnly = false;
  bool _notFullyPaidOnly = false;
  bool _isLoading = true;
  String? _errorMessage;
  int _requestId = 0;
  int _purchaseRequestId = 0;
  int _supplierRequestId = 0;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? StockApiService();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _purchaseSearchDebouncer.dispose();
    _supplierSearchDebouncer.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      _loadStock(),
      _loadCategories(),
      _loadActiveItems(),
      _loadPurchases(),
      _loadSuppliers(),
    ]);
  }

  Future<void> _loadStock({bool showLoader = true}) async {
    final requestId = ++_requestId;
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final fetched = await _apiService.fetchStock(
        branch: widget.branchId,
        lowOnly: _lowStockOnly,
        q: _searchQuery,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _stock = fetched;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load stock. Please try again.';
      });
    }
  }

  Future<void> _loadCategories() async {
    try {
      final fetched = await _apiService.fetchCategories();
      if (!mounted) return;
      setState(() => _categories = fetched);
    } catch (_) {
      // Categories dropdown stays empty if unavailable.
    }
  }

  Future<void> _loadActiveItems() async {
    try {
      final fetched = await _apiService.fetchItems(active: true);
      if (!mounted) return;
      setState(() => _activeItems = fetched);
    } catch (_) {
      // Item picker stays empty if unavailable.
    }
  }

  Future<void> _loadPurchases({bool showErrors = false}) async {
    final requestId = ++_purchaseRequestId;
    try {
      final fetched = await _apiService.fetchPurchases(
        branch: widget.branchId,
        dueOnly: _notFullyPaidOnly,
        q: _purchaseSearchQuery,
      );
      if (!mounted || requestId != _purchaseRequestId) return;
      setState(() => _purchases = fetched.results);
    } on ApiException catch (error) {
      if (!mounted || requestId != _purchaseRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _purchaseRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load purchases.');
    }
  }

  Future<void> _loadSuppliers({bool showErrors = false}) async {
    final requestId = ++_supplierRequestId;
    try {
      final fetched = await _apiService.fetchSuppliers(
        active: true,
        q: _supplierSearchQuery,
      );
      if (!mounted || requestId != _supplierRequestId) return;
      setState(() => _suppliers = fetched);
    } on ApiException catch (error) {
      if (!mounted || requestId != _supplierRequestId || !showErrors) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _supplierRequestId || !showErrors) return;
      AppSnackbar.error(context, message: 'Unable to load suppliers.');
    }
  }

  void _onSearchChanged(String query) {
    _searchQuery = query;
    _searchDebouncer.run(() => _loadStock(showLoader: false));
  }

  void _onLowStockChanged(bool value) {
    if (value == _lowStockOnly) return;
    _lowStockOnly = value;
    _loadStock(showLoader: false);
  }

  void _onPurchaseSearchChanged(String query) {
    _purchaseSearchQuery = query;
    _purchaseSearchDebouncer.run(() => _loadPurchases(showErrors: true));
  }

  void _onNotFullyPaidChanged(bool value) {
    if (value == _notFullyPaidOnly) return;
    _notFullyPaidOnly = value;
    _loadPurchases(showErrors: true);
  }

  void _onSupplierSearchChanged(String query) {
    _supplierSearchQuery = query;
    _supplierSearchDebouncer.run(() => _loadSuppliers(showErrors: true));
  }

  String _todayIso() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _defaultBranchId() {
    final explicit = widget.branchId?.trim() ?? '';
    if (explicit.isNotEmpty) return explicit;
    final branches = _stock?.branches ?? const <StockBranchModel>[];
    if (branches.isEmpty) return null;
    final main = branches.where((b) => b.isMain).firstOrNull;
    return (main ?? branches.first).id;
  }

  List<AppDropdownOption<String>> _buildCategoryOptions() {
    return _categories
        .where((c) => c.active)
        .map((c) => AppDropdownOption<String>(value: c.id, label: c.name))
        .toList(growable: false);
  }

  List<AppDropdownOption<String>> _buildSupplierOptions() {
    return _suppliers
        .where((s) => s.active)
        .map((s) => AppDropdownOption<String>(value: s.id, label: s.name))
        .toList(growable: false);
  }

  List<AppDropdownOption<String>> _buildItemOptions() {
    return _activeItems
        .map(
          (i) => AppDropdownOption<String>(
            value: i.id,
            label: i.sku.isNotEmpty ? '${i.name} (${i.sku})' : i.name,
          ),
        )
        .toList(growable: false);
  }

  Future<String?> _pickDateIso(BuildContext ctx) async {
    final picked = await showAppBsDatePicker(
      context: ctx,
      initialDate: DateTime.now(),
      firstDate: NepaliDateHelper.minSupportedAd,
      lastDate: NepaliDateHelper.maxSupportedAd,
      helpText: 'Purchase date (BS)',
    );
    if (picked == null) return null;
    return NepaliDateHelper.formatAdIso(picked);
  }

  Future<void> _openNewPurchase() async {
    final branchId = _defaultBranchId();
    if (branchId == null || branchId.isEmpty) {
      AppSnackbar.error(context, message: 'No branch available for purchase.');
      return;
    }

    final formData = await NewPurchaseSheet.show(
      context,
      supplierOptions: _buildSupplierOptions(),
      itemOptions: _buildItemOptions(),
      paymentModeOptions: _kPaymentModeOptions,
      calendarSystemText: 'BS',
      onPickDate: _pickDateIso,
    );
    if (formData == null || !mounted) return;

    final supplierId = formData.supplierId?.trim() ?? '';
    if (supplierId.isEmpty) {
      AppSnackbar.error(context, message: 'Please pick a supplier.');
      return;
    }

    try {
      final created = await _apiService.createPurchase(
        supplierId: supplierId,
        branchId: branchId,
        date: formData.dateText?.isNotEmpty == true
            ? formData.dateText
            : _todayIso(),
        billNo: formData.supplierBillNo,
        lines: formData.lines
            .map(
              (line) => (
                itemId: line.itemId,
                qty: line.quantity,
                rate: line.costPerUnit,
                taxType: null,
              ),
            )
            .toList(growable: false),
        paymentAmount: formData.paidNowAmount,
        paymentMode: formData.paymentModeId,
        paymentReference: formData.paymentReference,
      );
      if (!mounted) return;
      AppSnackbar.success(
        context,
        message: 'Purchase ${created.number} saved.',
      );
      await Future.wait<void>(<Future<void>>[
        _loadStock(showLoader: false),
        _loadPurchases(),
        _loadSuppliers(),
      ]);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to save purchase.');
    }
  }

  Future<void> _openPurchaseDetail(StockPurchaseViewModel purchase) async {
    await StockPurchaseDetailSheet.show(
      context,
      purchaseId: purchase.id,
      purchaseNumber: purchase.purchaseNumber,
      apiService: _apiService,
      paymentModeOptions: _kPaymentModeOptions,
      onChanged: () => Future.wait<void>(<Future<void>>[
        _loadStock(showLoader: false),
        _loadPurchases(),
        _loadSuppliers(),
      ]),
    );
  }

  Future<void> _openAddSupplier() async {
    final formData = await AddSupplierSheet.show(context);
    if (formData == null || !mounted) return;

    try {
      final created = await _apiService.createSupplier(
        name: formData.name,
        phone: formData.phone,
        pan: formData.pan,
        address: formData.address,
        notes: formData.notes,
      );
      if (!mounted) return;
      AppSnackbar.success(
        context,
        message: 'Supplier "${created.name}" added.',
      );
      await _loadSuppliers(showErrors: true);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to add supplier.');
    }
  }

  Future<void> _openSupplierDetail(StockSupplierViewModel supplier) async {
    await StockSupplierDetailSheet.show(
      context,
      supplierId: supplier.id,
      supplierName: supplier.name,
      apiService: _apiService,
      paymentModeOptions: _kPaymentModeOptions,
      branches: _stock?.branches ?? const <StockBranchModel>[],
      onChanged: () => Future.wait<void>(<Future<void>>[
        _loadStock(showLoader: false),
        _loadPurchases(),
        _loadSuppliers(),
      ]),
    );
  }

  Future<void> _openAddItem() async {
    final formData = await AddStockItemSheet.show(
      context,
      categoryOptions: _buildCategoryOptions(),
      taxOptions: _kTaxOptions,
    );
    if (formData == null || !mounted) return;

    try {
      final created = await _apiService.createItem(
        name: formData.name,
        sku: formData.sku,
        categoryId: formData.categoryId,
        unit: formData.unit,
        salePrice: formData.salePrice,
        taxType: formData.taxId,
        reorderLevel: formData.lowStockAt,
        forSale: formData.soldToPatients,
        useInTreatment: formData.usedInTreatment,
        notes: formData.notes,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Item "${created.name}" added.');
      await Future.wait<void>(<Future<void>>[
        _loadStock(showLoader: false),
        _loadActiveItems(),
      ]);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to add item.');
    }
  }

  Future<void> _openItemDetail(StockItemViewModel item) async {
    await StockItemDetailSheet.show(
      context,
      itemId: item.id,
      itemName: item.name,
      apiService: _apiService,
      categoryOptions: _buildCategoryOptions(),
      taxOptions: _kTaxOptions,
      branches: _stock?.branches ?? const <StockBranchModel>[],
      onChanged: () => _loadStock(showLoader: false),
    );
  }

  List<StockItemViewModel> _mapItems() {
    final stock = _stock;
    if (stock == null) return const <StockItemViewModel>[];
    return stock.rows
        .map(
          (row) => StockItemViewModel(
            id: row.id,
            name: row.name,
            sku: row.sku,
            categoryName: row.category,
            quantityText: row.qty % 1 == 0
                ? row.qty.toInt().toString()
                : row.qty.toString(),
            unit: row.unit,
            reorderAtText: row.reorderLevel % 1 == 0
                ? row.reorderLevel.toInt().toString()
                : row.reorderLevel.toString(),
            salePrice: row.salePrice,
            valueCost: row.value,
            isLowStock: row.low,
          ),
        )
        .toList(growable: false);
  }

  List<StockPurchaseViewModel> _mapPurchases() {
    return _purchases
        .map(
          (p) => StockPurchaseViewModel(
            id: p.id,
            purchaseNumber: p.number,
            supplierBillNo: p.billNo,
            dateText: p.dateBs.isNotEmpty ? p.dateBs : p.date,
            supplierName: p.supplierName,
            totalAmount: p.total,
            dueAmount: p.due,
            isPaid: p.due <= 0,
          ),
        )
        .toList(growable: false);
  }

  List<StockSupplierViewModel> _mapSuppliers() {
    return _suppliers
        .map(
          (s) => StockSupplierViewModel(
            id: s.id,
            name: s.name,
            phone: s.phone,
            pan: s.pan,
            address: s.address,
            notes: s.notes,
            dueAmount: s.due,
          ),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return StockPage(
      items: _mapItems(),
      purchases: _mapPurchases(),
      suppliers: _mapSuppliers(),
      categoryOptions: _buildCategoryOptions(),
      taxOptions: _kTaxOptions,
      supplierOptions: _buildSupplierOptions(),
      itemOptions: _buildItemOptions(),
      paymentModeOptions: _kPaymentModeOptions,
      lowStockOnly: _lowStockOnly,
      lowStockCount: _stock?.low,
      totalValueAtCost: _stock?.value,
      notFullyPaidOnly: _notFullyPaidOnly,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadInitial,
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          _loadStock(showLoader: false),
          _loadCategories(),
          _loadActiveItems(),
          _loadPurchases(),
          _loadSuppliers(),
        ]);
      },
      onItemSearchChanged: _onSearchChanged,
      onLowStockOnlyChanged: _onLowStockChanged,
      onAddItemTap: _openAddItem,
      onItemTap: _openItemDetail,
      onPurchaseSearchChanged: _onPurchaseSearchChanged,
      onNotFullyPaidChanged: _onNotFullyPaidChanged,
      onNewPurchaseTap: _openNewPurchase,
      onPurchaseTap: _openPurchaseDetail,
      onSupplierSearchChanged: _onSupplierSearchChanged,
      onAddSupplierTap: _openAddSupplier,
      onSupplierTap: _openSupplierDetail,
    );
  }
}
