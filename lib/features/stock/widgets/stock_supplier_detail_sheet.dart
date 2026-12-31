import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_api_service.dart';
import '../data/stock_model.dart';
import 'add_supplier_sheet.dart';

class StockSupplierDetailSheet extends StatefulWidget {
  const StockSupplierDetailSheet({
    required this.supplierId,
    required this.supplierName,
    required this.apiService,
    required this.paymentModeOptions,
    required this.branches,
    this.currencySymbol = 'Rs.',
    this.onChanged,
    super.key,
  });

  final String supplierId;
  final String supplierName;
  final StockApiService apiService;
  final List<AppDropdownOption<String>> paymentModeOptions;
  final List<StockBranchModel> branches;
  final String currencySymbol;
  final VoidCallback? onChanged;

  static Future<void> show(
    BuildContext context, {
    required String supplierId,
    required String supplierName,
    required StockApiService apiService,
    required List<AppDropdownOption<String>> paymentModeOptions,
    required List<StockBranchModel> branches,
    String currencySymbol = 'Rs.',
    VoidCallback? onChanged,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: supplierName.isNotEmpty ? supplierName : 'Supplier details',
      showCloseButton: true,
      builder: (_) => StockSupplierDetailSheet(
        supplierId: supplierId,
        supplierName: supplierName,
        apiService: apiService,
        paymentModeOptions: paymentModeOptions,
        branches: branches,
        currencySymbol: currencySymbol,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<StockSupplierDetailSheet> createState() =>
      _StockSupplierDetailSheetState();
}

class _StockSupplierDetailSheetState extends State<StockSupplierDetailSheet> {
  StockSupplierDetailModel? _detail;
  bool _loading = true;
  String? _error;
  bool _busy = false;
  bool _showPayForm = false;

  final _payAmountController = TextEditingController();
  final _payReferenceController = TextEditingController();
  String _payMode = 'cash';
  String? _payBranchId;
  String? _payError;

  @override
  void initState() {
    super.initState();
    if (widget.paymentModeOptions.isNotEmpty) {
      _payMode = widget.paymentModeOptions.first.value;
    }
    if (widget.branches.isNotEmpty) {
      final main = widget.branches.where((b) => b.isMain).firstOrNull;
      _payBranchId = (main ?? widget.branches.first).id;
    }
    _load();
  }

  @override
  void dispose() {
    _payAmountController.dispose();
    _payReferenceController.dispose();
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
      final detail = await widget.apiService.fetchSupplierDetail(
        widget.supplierId,
      );
      if (!mounted) return;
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
        _error = 'Unable to load supplier details.';
      });
    }
  }

  Future<void> _handleEdit() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final formData = await AddSupplierSheet.show(
      context,
      title: 'Edit supplier',
      submitLabel: 'Save changes',
      initialName: detail.name,
      initialPhone: detail.phone,
      initialPan: detail.pan,
      initialAddress: detail.address,
      initialNotes: detail.notes,
    );
    if (formData == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.apiService.updateSupplier(
        id: detail.id,
        name: formData.name,
        phone: formData.phone,
        pan: formData.pan,
        address: formData.address,
        notes: formData.notes,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Supplier updated.');
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to update supplier.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleToggleActive() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    setState(() => _busy = true);
    try {
      final nextActive = !detail.active;
      await widget.apiService.updateSupplier(
        id: detail.id,
        active: nextActive,
      );
      if (!mounted) return;
      AppSnackbar.success(
        context,
        message: nextActive ? 'Supplier activated.' : 'Supplier deactivated.',
      );
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to update supplier status.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitPay() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final amount = num.tryParse(_payAmountController.text.trim());
    final branchId = _payBranchId?.trim() ?? '';
    if (amount == null || amount <= 0) {
      setState(() => _payError = 'Enter a valid amount greater than 0.');
      return;
    }
    if (branchId.isEmpty) {
      setState(() => _payError = 'Select a branch.');
      return;
    }

    setState(() {
      _busy = true;
      _payError = null;
    });
    try {
      await widget.apiService.paySupplier(
        supplierId: detail.id,
        amount: amount,
        mode: _payMode,
        branchId: branchId,
        date: _todayIso(),
        reference: _payReferenceController.text,
      );
      if (!mounted) return;
      _payReferenceController.clear();
      setState(() {
        _showPayForm = false;
        _busy = false;
      });
      AppSnackbar.success(context, message: 'Payment recorded.');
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
        _payError = 'Unable to record payment.';
      });
    }
  }

  Future<void> _handleVoidPayment(StockSupplierPaymentModel payment) async {
    if (_busy) return;

    final reason = await AppReasonDialog.show(
      context,
      title: 'Void payment',
      message:
          'Void payment of ${widget.currencySymbol} ${payment.amount.toStringAsFixed(2)}? Its Day Book day must be open.',
      reasonLabel: 'Reason',
      reasonHint: 'Why is this payment being voided?',
      confirmLabel: 'Void payment',
      cancelLabel: 'Cancel',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Enter at least 2 characters.',
      minLength: 2,
      maxLength: 255,
      isDestructive: true,
    );
    if (reason == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.apiService.voidSupplierPayment(
        paymentId: payment.id,
        reason: reason,
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Payment voided.');
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to void payment.');
    } finally {
      if (mounted) setState(() => _busy = false);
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
        title: 'Could not load supplier',
        message: _error!,
        retryLabel: 'Retry',
        onRetry: _load,
      );
    }

    final detail = _detail;
    if (detail == null) return const SizedBox.shrink();

    final branchOptions = widget.branches
        .map((b) => AppDropdownOption<String>(value: b.id, label: b.name))
        .toList(growable: false);
    final validBranch =
        _payBranchId != null &&
            branchOptions.any((o) => o.value == _payBranchId)
        ? _payBranchId
        : null;
    final validMode =
        widget.paymentModeOptions.any((o) => o.value == _payMode)
        ? _payMode
        : (widget.paymentModeOptions.isNotEmpty
              ? widget.paymentModeOptions.first.value
              : null);

    final dueLabel = detail.due > 0
        ? 'Due ${widget.currencySymbol} ${detail.due.toStringAsFixed(2)}'
        : detail.due < 0
        ? 'Credit ${widget.currencySymbol} ${detail.due.abs().toStringAsFixed(2)}'
        : 'Nothing due';
    final dueTone = detail.due > 0
        ? StatusTone.warning
        : detail.due < 0
        ? StatusTone.success
        : StatusTone.neutral;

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
                label: detail.active ? 'Active' : 'Inactive',
                tone: detail.active ? StatusTone.success : StatusTone.neutral,
              ),
              StatusBadge(label: dueLabel, tone: dueTone),
            ],
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _SupplierRow(label: 'Phone', value: detail.phone),
                const SizedBox(height: 6),
                _SupplierRow(label: 'PAN / VAT', value: detail.pan),
                const SizedBox(height: 6),
                _SupplierRow(label: 'Address', value: detail.address),
                if (detail.notes.isNotEmpty) ...<Widget>[
                  const AppGap.s8(),
                  const AppDivider(),
                  const AppGap.s8(),
                  Text(
                    detail.notes,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const AppGap.s12(),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              AppButton(
                label: 'Edit supplier',
                leadingIcon: Icons.edit_outlined,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: _busy ? null : _handleEdit,
              ),
              AppButton(
                label: _showPayForm ? 'Hide payment' : 'Pay supplier',
                leadingIcon: Icons.payments_outlined,
                size: AppButtonSize.compact,
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _showPayForm = !_showPayForm;
                        _payError = null;
                      }),
              ),
              AppButton(
                label: detail.active ? 'Deactivate' : 'Activate',
                variant: detail.active
                    ? AppButtonVariant.dangerOutline
                    : AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: _busy ? null : _handleToggleActive,
              ),
            ],
          ),
          if (_showPayForm) ...<Widget>[
            const AppGap.s12(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Pay towards balance',
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const AppGap.s12(),
                  if (branchOptions.isNotEmpty) ...<Widget>[
                    AppDropdownField<String>(
                      label: 'Branch',
                      isRequired: true,
                      enabled: !_busy,
                      value: validBranch,
                      options: branchOptions,
                      onChanged: (v) => setState(() => _payBranchId = v),
                    ),
                    const AppGap.s12(),
                  ],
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
          if (detail.purchases.isNotEmpty) ...<Widget>[
            const AppGap.s16(),
            Text(
              'PURCHASES',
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
                children: List<Widget>.generate(detail.purchases.length, (
                  index,
                ) {
                  final purchase = detail.purchases[index];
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
                                    purchase.number,
                                    style: AppTextStyles.tabular(
                                      (textTheme.bodyMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    purchase.dateBs.isNotEmpty
                                        ? purchase.dateBs
                                        : purchase.date,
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: MoneyText(
                                      amount: purchase.total,
                                      currencySymbol: widget.currencySymbol,
                                      style: (textTheme.bodySmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  if (purchase.due > 0)
                                    Text(
                                      'Due ${purchase.due.toStringAsFixed(2)}',
                                      style: AppTextStyles.tabular(
                                        (textTheme.labelSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.warning.text,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (index < detail.purchases.length - 1)
                        const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
          ],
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
                  final metaParts = <String>[
                    if (payment.dateBs.isNotEmpty) payment.dateBs,
                    if (payment.purchaseNumber.isNotEmpty)
                      payment.purchaseNumber,
                    if (payment.reference.isNotEmpty) payment.reference,
                  ].join(' · ');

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
                                    payment.mode.toUpperCase(),
                                    style: (textTheme.bodySmall ??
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
                            if (metaParts.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                metaParts,
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                            ],
                            const AppGap.s8(),
                            Align(
                              alignment: Alignment.centerRight,
                              child: AppButton(
                                label: 'Void',
                                variant: AppButtonVariant.dangerOutline,
                                size: AppButtonSize.compact,
                                onPressed: _busy
                                    ? null
                                    : () => _handleVoidPayment(payment),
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
        ],
      ),
    );
  }
}

class _SupplierRow extends StatelessWidget {
  const _SupplierRow({required this.label, required this.value});

  final String label;
  final String value;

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
              color: colors.textSecondary,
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
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
