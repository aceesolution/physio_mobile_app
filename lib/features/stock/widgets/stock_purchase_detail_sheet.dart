import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_api_service.dart';
import '../data/stock_model.dart';

class StockPurchaseDetailSheet extends StatefulWidget {
  const StockPurchaseDetailSheet({
    required this.purchaseId,
    required this.purchaseNumber,
    required this.apiService,
    required this.paymentModeOptions,
    this.currencySymbol = 'Rs.',
    this.onChanged,
    super.key,
  });

  final String purchaseId;
  final String purchaseNumber;
  final StockApiService apiService;
  final List<AppDropdownOption<String>> paymentModeOptions;
  final String currencySymbol;
  final VoidCallback? onChanged;

  static Future<void> show(
    BuildContext context, {
    required String purchaseId,
    required String purchaseNumber,
    required StockApiService apiService,
    required List<AppDropdownOption<String>> paymentModeOptions,
    String currencySymbol = 'Rs.',
    VoidCallback? onChanged,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: purchaseNumber.isNotEmpty ? purchaseNumber : 'Purchase details',
      showCloseButton: true,
      builder: (_) => StockPurchaseDetailSheet(
        purchaseId: purchaseId,
        purchaseNumber: purchaseNumber,
        apiService: apiService,
        paymentModeOptions: paymentModeOptions,
        currencySymbol: currencySymbol,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<StockPurchaseDetailSheet> createState() =>
      _StockPurchaseDetailSheetState();
}

class _StockPurchaseDetailSheetState extends State<StockPurchaseDetailSheet> {
  StockPurchaseDetailModel? _detail;
  bool _loading = true;
  String? _error;
  bool _busy = false;
  bool _showPayForm = false;
  bool _showReturnForm = false;

  final _payAmountController = TextEditingController();
  final _payReferenceController = TextEditingController();
  String _payMode = 'cash';
  String? _payError;

  final _returnReasonController = TextEditingController();
  final Map<String, TextEditingController> _returnQtyControllers =
      <String, TextEditingController>{};
  String? _returnError;

  @override
  void initState() {
    super.initState();
    if (widget.paymentModeOptions.isNotEmpty) {
      _payMode = widget.paymentModeOptions.first.value;
    }
    _load();
  }

  @override
  void dispose() {
    _payAmountController.dispose();
    _payReferenceController.dispose();
    _returnReasonController.dispose();
    for (final c in _returnQtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _todayIso() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await widget.apiService.fetchPurchaseDetail(
        widget.purchaseId,
      );
      if (!mounted) return;
      for (final item in detail.items) {
        _returnQtyControllers.putIfAbsent(
          item.id,
          () => TextEditingController(),
        );
      }
      setState(() {
        _detail = detail;
        _payAmountController.text = detail.due > 0
            ? detail.due.toStringAsFixed(2)
            : '';
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load purchase details.';
      });
    }
  }

  Future<void> _submitPay() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final amount = num.tryParse(_payAmountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _payError = 'Enter a valid amount greater than 0.');
      return;
    }

    setState(() {
      _busy = true;
      _payError = null;
    });
    try {
      await widget.apiService.paySupplier(
        supplierId: detail.supplier,
        amount: amount,
        mode: _payMode,
        branchId: detail.branch,
        date: detail.date.isNotEmpty ? detail.date : _todayIso(),
        reference: _payReferenceController.text,
        purchaseId: detail.id,
      );
      if (!mounted) return;
      _payReferenceController.clear();
      setState(() {
        _showPayForm = false;
        _busy = false;
      });
      AppSnackbar.success(context, message: 'Supplier payment recorded.');
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _payError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _payError = 'Unable to record supplier payment.';
      });
    }
  }

  Future<void> _submitReturn() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final reason = _returnReasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _returnError = 'Enter a return reason.');
      return;
    }

    final lines = <({String purchaseItemId, num qty})>[];
    for (final item in detail.items) {
      final raw = _returnQtyControllers[item.id]?.text.trim() ?? '';
      if (raw.isEmpty) continue;
      final qty = num.tryParse(raw);
      if (qty == null || qty <= 0) {
        setState(() => _returnError = 'Enter a valid return quantity.');
        return;
      }
      if (qty > item.returnableQty) {
        setState(
          () => _returnError =
              'Return qty for "${item.itemName}" exceeds available (${item.returnableQty}).',
        );
        return;
      }
      lines.add((purchaseItemId: item.id, qty: qty));
    }

    if (lines.isEmpty) {
      setState(() => _returnError = 'Enter quantity for at least one item.');
      return;
    }

    setState(() {
      _busy = true;
      _returnError = null;
    });
    try {
      await widget.apiService.returnPurchase(
        id: detail.id,
        date: _todayIso(),
        reason: reason,
        lines: lines,
      );
      if (!mounted) return;
      _returnReasonController.clear();
      for (final c in _returnQtyControllers.values) {
        c.clear();
      }
      setState(() {
        _showReturnForm = false;
        _busy = false;
      });
      AppSnackbar.success(context, message: 'Purchase return recorded.');
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _returnError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _returnError = 'Unable to record purchase return.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SkeletonBox(width: double.infinity, height: 24),
            AppGap.s12(),
            SkeletonBox(width: double.infinity, height: 120),
          ],
        ),
      );
    }

    if (_error != null) {
      return ErrorView(
        title: 'Could not load purchase',
        message: _error!,
        retryLabel: 'Retry',
        onRetry: _load,
      );
    }

    final detail = _detail;
    if (detail == null) return const SizedBox.shrink();

    final hasReturnable = detail.items.any((i) => i.returnableQty > 0);
    final validMode =
        widget.paymentModeOptions.any((o) => o.value == _payMode)
        ? _payMode
        : (widget.paymentModeOptions.isNotEmpty
              ? widget.paymentModeOptions.first.value
              : null);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            children: <Widget>[
              StatusBadge(
                label: detail.due > 0
                    ? 'Due ${widget.currencySymbol} ${detail.due.toStringAsFixed(2)}'
                    : 'Paid',
                tone: detail.due > 0 ? StatusTone.warning : StatusTone.success,
              ),
              if (detail.dateBs.isNotEmpty)
                StatusBadge(label: detail.dateBs, tone: StatusTone.neutral),
            ],
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _PurchaseRow(label: 'Supplier', value: detail.supplierName),
                if (detail.billNo.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  _PurchaseRow(label: 'Bill no.', value: detail.billNo),
                ],
                if (detail.branchName.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  _PurchaseRow(label: 'Branch', value: detail.branchName),
                ],
                const AppGap.s8(),
                const AppDivider(),
                const AppGap.s8(),
                _PurchaseRow(
                  label: 'Subtotal',
                  value:
                      '${widget.currencySymbol} ${detail.subtotal.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 4),
                _PurchaseRow(
                  label: 'VAT',
                  value:
                      '${widget.currencySymbol} ${detail.vat.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 4),
                _PurchaseRow(
                  label: 'Total',
                  value:
                      '${widget.currencySymbol} ${detail.total.toStringAsFixed(2)}',
                  emphasized: true,
                ),
                if (detail.returned > 0) ...<Widget>[
                  const SizedBox(height: 4),
                  _PurchaseRow(
                    label: 'Returned',
                    value:
                        '${widget.currencySymbol} ${detail.returned.toStringAsFixed(2)}',
                  ),
                ],
                const SizedBox(height: 4),
                _PurchaseRow(
                  label: 'Paid',
                  value:
                      '${widget.currencySymbol} ${detail.paid.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 4),
                _PurchaseRow(
                  label: 'Due',
                  value:
                      '${widget.currencySymbol} ${detail.due.toStringAsFixed(2)}',
                  emphasized: detail.due > 0,
                ),
              ],
            ),
          ),
          if (detail.due > 0 || hasReturnable) ...<Widget>[
            const AppGap.s12(),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                if (detail.due > 0)
                  AppButton(
                    label: _showPayForm ? 'Hide payment' : 'Pay due',
                    leadingIcon: Icons.payments_outlined,
                    size: AppButtonSize.compact,
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _showPayForm = !_showPayForm;
                            if (_showPayForm) _showReturnForm = false;
                            _payError = null;
                          }),
                  ),
                if (hasReturnable)
                  AppButton(
                    label: _showReturnForm ? 'Hide return' : 'Return items',
                    leadingIcon: Icons.assignment_return_outlined,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _showReturnForm = !_showReturnForm;
                            if (_showReturnForm) _showPayForm = false;
                            _returnError = null;
                          }),
                  ),
              ],
            ),
          ],
          if (_showPayForm) ...<Widget>[
            const AppGap.s12(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Pay supplier',
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppGap.s12(),
                  AppTextField(
                    controller: _payAmountController,
                    label: 'Amount (${widget.currencySymbol})',
                    isRequired: true,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                  ),
                  const AppGap.s12(),
                  AppDropdownField<String>(
                    label: 'Payment mode',
                    isRequired: true,
                    enabled: !_busy && widget.paymentModeOptions.isNotEmpty,
                    value: validMode,
                    options: widget.paymentModeOptions,
                    onChanged: (v) {
                      if (v != null) setState(() => _payMode = v);
                    },
                  ),
                  const AppGap.s12(),
                  AppTextField(
                    controller: _payReferenceController,
                    label: 'Reference',
                    enabled: !_busy,
                  ),
                  if (_payError != null) ...<Widget>[
                    const AppGap.s8(),
                    Text(
                      _payError!,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.danger.text),
                    ),
                  ],
                  const AppGap.s12(),
                  AppButton(
                    label: _busy ? 'Saving...' : 'Record payment',
                    isFullWidth: true,
                    onPressed: _busy ? null : _submitPay,
                  ),
                ],
              ),
            ),
          ],
          if (_showReturnForm) ...<Widget>[
            const AppGap.s12(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Return items',
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppGap.s12(),
                  AppTextField(
                    controller: _returnReasonController,
                    label: 'Reason',
                    hintText: 'e.g. expired, damaged',
                    isRequired: true,
                    enabled: !_busy,
                  ),
                  const AppGap.s12(),
                  ...detail.items
                      .where((i) => i.returnableQty > 0)
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                          child: AppTextField(
                            controller: _returnQtyControllers[item.id],
                            label:
                                '${item.itemName} (max ${item.returnableQty} ${item.unit})',
                            hintText: '0',
                            enabled: !_busy,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (_returnError != null) ...<Widget>[
                    const AppGap.s8(),
                    Text(
                      _returnError!,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.danger.text),
                    ),
                  ],
                  const AppGap.s12(),
                  AppButton(
                    label: _busy ? 'Saving...' : 'Submit return',
                    isFullWidth: true,
                    onPressed: _busy ? null : _submitReturn,
                  ),
                ],
              ),
            ),
          ],
          const AppGap.s16(),
          Text(
            'ITEMS',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s8(),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List<Widget>.generate(detail.items.length, (index) {
                final item = detail.items[index];
                return Column(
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
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  item.itemName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: (textTheme.bodyMedium ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: MoneyText(
                                    amount: item.amount + item.vat,
                                    currencySymbol: widget.currencySymbol,
                                    style: (textTheme.bodyMedium ??
                                            const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: AppSpacing.s12,
                            runSpacing: 2,
                            children: <Widget>[
                              Text(
                                '${item.qty} ${item.unit} × ${widget.currencySymbol} ${item.rate.toStringAsFixed(2)}',
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                              if (item.vat > 0)
                                Text(
                                  'VAT ${widget.currencySymbol} ${item.vat.toStringAsFixed(2)}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                              if (item.returnedQty > 0)
                                Text(
                                  'Returned: ${item.returnedQty}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.warning.text),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (index < detail.items.length - 1) const AppDivider(),
                  ],
                );
              }),
            ),
          ),
          if (detail.payments.isNotEmpty) ...<Widget>[
            const AppGap.s16(),
            Text(
              'PAYMENTS',
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
              ),
            ),
            const AppGap.s8(),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(detail.payments.length, (
                  index,
                ) {
                  final payment = detail.payments[index];
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s16,
                          vertical: AppSpacing.s12,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    payment.mode.toUpperCase(),
                                    style: (textTheme.bodySmall ??
                                            const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  Text(
                                    <String>[
                                      if (payment.dateBs.isNotEmpty)
                                        payment.dateBs,
                                      if (payment.reference.isNotEmpty)
                                        payment.reference,
                                    ].join(' · '),
                                    style: AppTextStyles.tabular(
                                      (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: MoneyText(
                                  amount: payment.amount,
                                  currencySymbol: widget.currencySymbol,
                                  style: (textTheme.bodyMedium ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.success.text,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (index < detail.payments.length - 1)
                        const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
          ],
          if (detail.returns.isNotEmpty) ...<Widget>[
            const AppGap.s16(),
            Text(
              'RETURNS',
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.7,
              ),
            ),
            const AppGap.s8(),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(detail.returns.length, (index) {
                  final ret = detail.returns[index];
                  return Column(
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
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    ret.reason.isNotEmpty
                                        ? ret.reason
                                        : 'Return',
                                    style: (textTheme.bodyMedium ??
                                            const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MoneyText(
                                      amount: ret.amount,
                                      currencySymbol: widget.currencySymbol,
                                      style: (textTheme.bodyMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.warning.text,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (ret.dateBs.isNotEmpty)
                              Text(
                                ret.dateBs,
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (index < detail.returns.length - 1) const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PurchaseRow extends StatelessWidget {
  const _PurchaseRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Flexible(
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
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : '—',
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.tabular(
              (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: value.isNotEmpty
                    ? colors.textPrimary
                    : colors.textSubtle,
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
