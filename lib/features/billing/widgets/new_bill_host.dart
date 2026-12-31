import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/billing_api_service.dart';
import '../data/billing_model.dart';
import '../data/billing_view_models.dart';
import '../pages/new_bill_page.dart';
import 'bill_detail_host.dart';

const List<AppDropdownOption<String>> _kDiscountTypeOptions =
    <AppDropdownOption<String>>[
      AppDropdownOption<String>(value: 'percent', label: '%'),
      AppDropdownOption<String>(value: 'fixed', label: 'Fixed (Rs.)'),
    ];

const List<AppDropdownOption<String>> _kPaymentModeOptions =
    <AppDropdownOption<String>>[
      AppDropdownOption<String>(value: 'cash', label: 'Cash'),
      AppDropdownOption<String>(value: 'esewa', label: 'eSewa'),
      AppDropdownOption<String>(value: 'khalti', label: 'Khalti'),
      AppDropdownOption<String>(value: 'fonepay', label: 'Fonepay QR'),
      AppDropdownOption<String>(value: 'bank', label: 'Bank transfer'),
      AppDropdownOption<String>(value: 'card', label: 'Card (POS)'),
      AppDropdownOption<String>(value: 'advance', label: 'Advance balance'),
    ];

class NewBillHost extends StatefulWidget {
  const NewBillHost({
    required this.invoiceId,
    this.initialDraft,
    this.apiService,
    super.key,
  });

  final String invoiceId;
  final InvoiceDetailModel? initialDraft;
  final BillingApiService? apiService;

  @override
  State<NewBillHost> createState() => _NewBillHostState();
}

class _NewBillHostState extends State<NewBillHost> {
  late final BillingApiService _apiService;
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _discountReasonController =
      TextEditingController();
  final TextEditingController _buyerNameController = TextEditingController();
  final TextEditingController _buyerPanController = TextEditingController();
  final Debouncer _discountDebouncer = Debouncer(
    duration: const Duration(milliseconds: 450),
  );

  InvoiceDetailModel? _draft;
  List<BillingPriceCategoryModel> _categories =
      const <BillingPriceCategoryModel>[];
  List<BillingServiceModel> _services = const <BillingServiceModel>[];
  List<BillingPackageOptionModel> _packages =
      const <BillingPackageOptionModel>[];
  List<BillingSellableItemModel> _products = const <BillingSellableItemModel>[];

  String _discountType = 'percent';
  List<NewBillPaymentDraft> _payments = <NewBillPaymentDraft>[
    const NewBillPaymentDraft(id: 'pay-0', modeId: 'cash', amountText: ''),
  ];
  int _paymentSeq = 1;
  bool _autoFillFullAmount = false;
  bool _suppressDiscountListener = false;
  String _lastPatchedDiscount = '';
  String _lastPatchedReason = '';

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? BillingApiService();
    _discountController.addListener(_onDiscountFieldChanged);
    _discountReasonController.addListener(_onDiscountFieldChanged);
    _loadInitial();
  }

  @override
  void dispose() {
    _discountDebouncer.dispose();
    _discountController.removeListener(_onDiscountFieldChanged);
    _discountReasonController.removeListener(_onDiscountFieldChanged);
    _discountController.dispose();
    _discountReasonController.dispose();
    _buyerNameController.dispose();
    _buyerPanController.dispose();
    super.dispose();
  }

  void _onDiscountFieldChanged() {
    if (_suppressDiscountListener || _draft == null) return;
    final val = _discountController.text.trim();
    final reason = _discountReasonController.text.trim();
    if (val == _lastPatchedDiscount && reason == _lastPatchedReason) return;
    _discountDebouncer.run(() {
      if (!mounted || _draft == null || _isSaving) return;
      final currentVal = _discountController.text.trim();
      final currentReason = _discountReasonController.text.trim();
      if (currentVal == _lastPatchedDiscount &&
          currentReason == _lastPatchedReason) {
        return;
      }
      _patchDraft(includeFormFields: true);
    });
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final draft = widget.initialDraft ??
          await _apiService.fetchInvoiceDetail(widget.invoiceId);
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _apiService.fetchPriceCategories(),
        _apiService.fetchServices(),
        _apiService.fetchPackages(),
        _apiService.fetchSellableItems(branchId: draft.branch),
      ]);
      if (!mounted) return;
      _applyDraft(draft);
      setState(() {
        _categories = results[0] as List<BillingPriceCategoryModel>;
        _services = results[1] as List<BillingServiceModel>;
        _packages = results[2] as List<BillingPackageOptionModel>;
        _products = results[3] as List<BillingSellableItemModel>;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load draft bill.';
      });
    }
  }

  void _applyDraft(InvoiceDetailModel draft) {
    _draft = draft;
    _discountType = draft.manualDiscountType.isNotEmpty
        ? draft.manualDiscountType
        : 'percent';
    final discVal = double.tryParse(draft.manualDiscountValue) ?? 0;
    final nextDiscText = discVal > 0 ? draft.manualDiscountValue : '';

    _suppressDiscountListener = true;
    if (_discountController.text.trim() != nextDiscText) {
      _discountController.text = nextDiscText;
    }
    if (_discountReasonController.text.trim() != draft.discountReason) {
      _discountReasonController.text = draft.discountReason;
    }
    if (_buyerNameController.text.trim() != draft.buyerName) {
      _buyerNameController.text = draft.buyerName;
    }
    if (_buyerPanController.text.trim() != draft.buyerPan) {
      _buyerPanController.text = draft.buyerPan;
    }
    _lastPatchedDiscount = _discountController.text.trim();
    _lastPatchedReason = _discountReasonController.text.trim();
    _suppressDiscountListener = false;

    // Keep "Full amount" payment synced when server recalculates total (e.g. discount).
    if (_autoFillFullAmount && _payments.length == 1) {
      final first = _payments.first;
      _payments = <NewBillPaymentDraft>[
        NewBillPaymentDraft(
          id: first.id,
          modeId: first.modeId ?? 'cash',
          amountText: draft.totalAmount.toStringAsFixed(2),
        ),
      ];
    }
  }

  List<DraftLineInput> _existingLines() {
    final draft = _draft;
    if (draft == null) return const <DraftLineInput>[];
    return draft.items
        .map(
          (item) => DraftLineInput(
            serviceId: item.service,
            packageId: item.package,
            productId: item.product,
            description: item.description,
            qty: item.qty,
            rate: item.rate,
            taxType: item.taxType.isNotEmpty ? item.taxType : 'exempt',
          ),
        )
        .toList();
  }

  Future<void> _patchDraft({
    List<DraftLineInput>? items,
    String? priceCategoryId,
    String? discountType,
    bool includeFormFields = false,
  }) async {
    final draft = _draft;
    if (draft == null) return;

    setState(() => _isSaving = true);
    try {
      final updated = await _apiService.patchInvoiceDraft(
        draft.id,
        items: items,
        priceCategoryId: priceCategoryId,
        manualDiscountType: discountType ?? (includeFormFields ? _discountType : null),
        manualDiscountValue: includeFormFields ? _discountController.text : null,
        discountReason: includeFormFields ? _discountReasonController.text : null,
        buyerName: includeFormFields ? _buyerNameController.text : null,
        buyerPan: includeFormFields ? _buyerPanController.text : null,
      );
      if (!mounted) return;
      setState(() {
        _applyDraft(updated);
        _isSaving = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: 'Unable to update draft bill.');
    }
  }

  List<AppPickerOption<String>> _buildCatalogPickerOptions() {
    final options = <AppPickerOption<String>>[];
    for (final s in _services.where((e) => e.active)) {
      options.add(
        AppPickerOption<String>(
          value: 'service:${s.id}',
          label: s.name,
          subtitle:
              'Service · ${Money.format(double.tryParse(s.price) ?? 0)}',
        ),
      );
    }
    for (final p in _packages.where((e) => e.active)) {
      options.add(
        AppPickerOption<String>(
          value: 'package:${p.id}',
          label: p.name,
          subtitle:
              'Package · ${p.sessions} sessions · ${Money.format(double.tryParse(p.price) ?? 0)}',
        ),
      );
    }
    for (final prod in _products) {
      options.add(
        AppPickerOption<String>(
          value: 'product:${prod.id}',
          label: prod.name,
          subtitle:
              'Product · ${prod.qty} ${prod.unit} left · ${Money.format(double.tryParse(prod.salePrice) ?? 0)}',
        ),
      );
    }
    return options;
  }

  Future<void> _handleAddCatalogItem(String? key) async {
    if (key == null || !key.contains(':')) return;
    final split = key.indexOf(':');
    final kind = key.substring(0, split);
    final id = key.substring(split + 1);

    DraftLineInput? newLine;
    if (kind == 'service') {
      final s = _services.where((e) => e.id == id).firstOrNull;
      if (s != null) {
        newLine = DraftLineInput(
          serviceId: s.id,
          description: s.name,
          rate: s.price,
          taxType: s.taxType,
        );
      }
    } else if (kind == 'package') {
      final p = _packages.where((e) => e.id == id).firstOrNull;
      if (p != null) {
        newLine = DraftLineInput(
          packageId: p.id,
          description: p.name,
          rate: p.price,
          taxType: 'exempt',
        );
      }
    } else if (kind == 'product') {
      final prod = _products.where((e) => e.id == id).firstOrNull;
      if (prod != null) {
        newLine = DraftLineInput(
          productId: prod.id,
          description: prod.name,
          rate: prod.salePrice,
          taxType: prod.taxType,
        );
      }
    }

    if (newLine == null) return;
    final nextItems = <DraftLineInput>[..._existingLines(), newLine];
    await _patchDraft(items: nextItems, includeFormFields: true);
  }

  Future<void> _handleAddOtherItem() async {
    final descCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final rateCtrl = TextEditingController();

    final added = await AppBottomSheet.show<DraftLineInput>(
      context,
      title: 'Other item',
      showCloseButton: true,
      builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(
              controller: descCtrl,
              label: 'Description',
              hintText: 'Item or service name',
              isRequired: true,
            ),
            const AppGap.s12(),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppTextField(
                    controller: qtyCtrl,
                    label: 'Qty',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: rateCtrl,
                    label: 'Rate (Rs.)',
                    isRequired: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            const AppGap.s16(),
            AppButton(
              label: 'Add item',
              isFullWidth: true,
              onPressed: () {
                final desc = descCtrl.text.trim();
                final rate = double.tryParse(rateCtrl.text.trim());
                final qty = double.tryParse(qtyCtrl.text.trim()) ?? 1;
                if (desc.isEmpty || rate == null || rate < 0 || qty <= 0) {
                  AppSnackbar.error(
                    sheetContext,
                    message: 'Enter a description, valid quantity, and rate.',
                  );
                  return;
                }
                Navigator.of(sheetContext).pop(
                  DraftLineInput(
                    description: desc,
                    qty: qty.toStringAsFixed(2),
                    rate: rate.toStringAsFixed(2),
                  ),
                );
              },
            ),
          ],
        ),
    );

    descCtrl.dispose();
    qtyCtrl.dispose();
    rateCtrl.dispose();
    if (added == null || !mounted) return;
    await _patchDraft(
      items: <DraftLineInput>[..._existingLines(), added],
      includeFormFields: true,
    );
  }

  Future<void> _handleRemoveLine(BillingLineItem line) async {
    final draft = _draft;
    if (draft == null) return;
    final nextItems = draft.items
        .where((i) => i.id != line.id)
        .map(
          (i) => DraftLineInput(
            serviceId: i.service,
            packageId: i.package,
            productId: i.product,
            description: i.description,
            qty: i.qty,
            rate: i.rate,
            taxType: i.taxType.isNotEmpty ? i.taxType : 'exempt',
          ),
        )
        .toList(growable: false);
    await _patchDraft(items: nextItems, includeFormFields: true);
  }

  double get _enteredPaymentsTotal {
    return _payments.fold<double>(
      0,
      (sum, p) => sum + (double.tryParse(p.amountText.trim()) ?? 0),
    );
  }

  String _balanceNote() {
    final draft = _draft;
    if (draft == null) return '';
    final remaining = draft.totalAmount - _enteredPaymentsTotal;
    if (remaining <= 0.004) return 'Fully paid.';
    return 'Due after payment: ${Money.format(remaining)}';
  }

  Future<void> _handleIssueBill() async {
    final draft = _draft;
    if (draft == null) return;
    if (draft.items.isEmpty) {
      AppSnackbar.error(
        context,
        message: 'Add at least one item before issuing.',
      );
      return;
    }

    _discountDebouncer.cancel();
    setState(() => _isSaving = true);
    try {
      // Save any pending discount/buyer details and use the SERVER-recalculated total.
      final updatedDraft = await _apiService.patchInvoiceDraft(
        draft.id,
        manualDiscountType: _discountType,
        manualDiscountValue: _discountController.text,
        discountReason: _discountReasonController.text,
        buyerName: _buyerNameController.text,
        buyerPan: _buyerPanController.text,
      );
      if (!mounted) return;
      setState(() => _applyDraft(updatedDraft));

      final payInputs = _payments
          .where((p) {
            final amt = double.tryParse(p.amountText.trim()) ?? 0;
            return amt > 0 && (p.modeId?.isNotEmpty ?? false);
          })
          .map(
            (p) => InvoicePaymentInput(
              amount: (double.tryParse(p.amountText.trim()) ?? 0)
                  .toStringAsFixed(2),
              mode: p.modeId!,
            ),
          )
          .toList(growable: false);

      final totalPaying = payInputs.fold<double>(
        0,
        (sum, p) => sum + (double.tryParse(p.amount) ?? 0),
      );
      if (totalPaying > updatedDraft.totalAmount + 0.004) {
        setState(() => _isSaving = false);
        AppSnackbar.error(
          context,
          message:
              'Payments (${Money.format(totalPaying)}) exceed bill total (${Money.format(updatedDraft.totalAmount)}) after discount. Please adjust the payment amount.',
        );
        return;
      }

      final issued = await _apiService.issueInvoice(
        updatedDraft.id,
        payments: payInputs,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Bill ${issued.number} issued.');
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => BillDetailHost(
            invoiceId: issued.id,
            initialDetail: issued,
            apiService: _apiService,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: 'Unable to issue bill.');
    }
  }

  Future<void> _handleDiscardDraft() async {
    final draft = _draft;
    if (draft == null) return;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Discard draft',
      message: 'Delete this draft bill permanently?',
      confirmLabel: 'Discard',
      cancelLabel: 'Keep',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _apiService.deleteDraftInvoice(draft.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      AppSnackbar.error(context, message: 'Unable to discard draft.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'New bill'),
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              SkeletonBox(width: double.infinity, height: 120),
              AppGap.s12(),
              SkeletonBox(width: double.infinity, height: 140),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null || _draft == null) {
      return AppScaffold(
        appBar: const AppAppBar(title: 'New bill'),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ErrorView(
            title: 'Could not load draft bill',
            message: _errorMessage ?? 'Draft bill not found.',
            retryLabel: 'Retry',
            onRetry: _loadInitial,
          ),
        ),
      );
    }

    final draft = _draft!;
    final lines = draft.items
        .map(
          (i) => BillingLineItem(
            id: i.id,
            name: i.description,
            qtyText: i.qty,
            rateText: Money.format(i.rateValue),
            discountText: i.discountValue > 0.004
                ? Money.format(i.discountValue)
                : '',
            amountText: Money.format(i.amountValue),
          ),
        )
        .toList(growable: false);

    return NewBillPage(
      patientName: draft.patientName,
      patientMeta: <String>[
        if (draft.patientCode.isNotEmpty) draft.patientCode,
        if (draft.patientPhone.isNotEmpty) draft.patientPhone,
      ].join(' · '),
      priceCategoryOptions: _categories
          .where((c) => c.active)
          .map(
            (c) => AppDropdownOption<String>(value: c.id, label: c.name),
          )
          .toList(growable: false),
      selectedPriceCategoryId: draft.priceCategory,
      onPriceCategoryChanged: (id) {
        if (id != null && id != draft.priceCategory) {
          _patchDraft(priceCategoryId: id, includeFormFields: true);
        }
      },
      catalogPickerOptions: _buildCatalogPickerOptions(),
      onAddCatalogItem: _handleAddCatalogItem,
      onAddOtherItemTap: _handleAddOtherItem,
      lines: lines,
      onRemoveLine: _handleRemoveLine,
      discountTypeOptions: _kDiscountTypeOptions,
      selectedDiscountTypeId: _discountType,
      onDiscountTypeChanged: (val) {
        if (val != null) {
          setState(() => _discountType = val);
          _patchDraft(discountType: val, includeFormFields: true);
        }
      },
      discountController: _discountController,
      discountReasonController: _discountReasonController,
      buyerNameController: _buyerNameController,
      buyerPanController: _buyerPanController,
      subtotalText: Money.format(draft.subtotalAmount),
      discountSummaryText: draft.discountAmount > 0.004
          ? '-${Money.format(draft.discountAmount)}'
          : '',
      vatText: draft.vatAmount > 0.004 ? Money.format(draft.vatAmount) : '',
      totalText: Money.format(draft.totalAmount),
      amountInWords: draft.totalInWords,
      paymentModeOptions: _kPaymentModeOptions,
      payments: _payments,
      onAddPaymentSplit: () {
        setState(() {
          _autoFillFullAmount = false;
          _payments = <NewBillPaymentDraft>[
            ..._payments,
            NewBillPaymentDraft(
              id: 'pay-${_paymentSeq++}',
              modeId: 'cash',
              amountText: '',
            ),
          ];
        });
      },
      onFillFullAmount: () {
        setState(() {
          _autoFillFullAmount = true;
          _payments = <NewBillPaymentDraft>[
            NewBillPaymentDraft(
              id: _payments.isNotEmpty ? _payments.first.id : 'pay-0',
              modeId: _payments.isNotEmpty
                  ? (_payments.first.modeId ?? 'cash')
                  : 'cash',
              amountText: draft.totalAmount.toStringAsFixed(2),
            ),
          ];
        });
      },
      fullAmountLabel: 'Full amount (${Money.format(draft.totalAmount)})',
      balanceNote: _balanceNote(),
      onPaymentModeChanged: (paymentId, modeId) {
        setState(() {
          _payments = _payments
              .map(
                (p) => p.id == paymentId
                    ? NewBillPaymentDraft(
                        id: p.id,
                        modeId: modeId,
                        amountText: p.amountText,
                      )
                    : p,
              )
              .toList(growable: false);
        });
      },
      onPaymentAmountChanged: (paymentId, amountText) {
        setState(() {
          _autoFillFullAmount = false;
          _payments = _payments
              .map(
                (p) => p.id == paymentId
                    ? NewBillPaymentDraft(
                        id: p.id,
                        modeId: p.modeId,
                        amountText: amountText,
                      )
                    : p,
              )
              .toList(growable: false);
        });
      },
      onRemovePayment: _payments.length > 1
          ? (paymentId) {
              setState(() {
                _payments = _payments
                    .where((p) => p.id != paymentId)
                    .toList(growable: false);
              });
            }
          : null,
      onIssueBill: _handleIssueBill,
      onDiscardDraft: _handleDiscardDraft,
      isSubmitting: _isSaving,
    );
  }
}
