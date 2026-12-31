import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class _PurchaseLineDraft {
  _PurchaseLineDraft()
    : qtyController = TextEditingController(),
      costController = TextEditingController();

  String? itemId;
  final TextEditingController qtyController;
  final TextEditingController costController;

  num get lineTotal {
    final qty = num.tryParse(qtyController.text.trim()) ?? 0;
    final cost = num.tryParse(costController.text.trim()) ?? 0;
    return qty > 0 && cost > 0 ? qty * cost : 0;
  }

  void dispose() {
    qtyController.dispose();
    costController.dispose();
  }
}

class NewPurchaseSheet extends StatefulWidget {
  const NewPurchaseSheet({
    this.supplierOptions = const <AppDropdownOption<String>>[],
    this.itemOptions = const <AppDropdownOption<String>>[],
    this.paymentModeOptions = const <AppDropdownOption<String>>[],
    this.currencySymbol = 'Rs.',
    this.initialDateText,
    this.calendarSystemText = 'BS',
    this.onPickDate,
    super.key,
  });

  final List<AppDropdownOption<String>> supplierOptions;
  final List<AppDropdownOption<String>> itemOptions;
  final List<AppDropdownOption<String>> paymentModeOptions;
  final String currencySymbol;
  final String? initialDateText;
  final String? calendarSystemText;
  final Future<String?> Function(BuildContext context)? onPickDate;

  static Future<NewPurchaseFormData?> show(
    BuildContext context, {
    List<AppDropdownOption<String>> supplierOptions =
        const <AppDropdownOption<String>>[],
    List<AppDropdownOption<String>> itemOptions =
        const <AppDropdownOption<String>>[],
    List<AppDropdownOption<String>> paymentModeOptions =
        const <AppDropdownOption<String>>[],
    String currencySymbol = 'Rs.',
    String? initialDateText,
    String? calendarSystemText = 'BS',
    Future<String?> Function(BuildContext context)? onPickDate,
  }) {
    return AppBottomSheet.show<NewPurchaseFormData>(
      context,
      title: 'New purchase',
      showCloseButton: true,
      builder: (_) => NewPurchaseSheet(
        supplierOptions: supplierOptions,
        itemOptions: itemOptions,
        paymentModeOptions: paymentModeOptions,
        currencySymbol: currencySymbol,
        initialDateText: initialDateText,
        calendarSystemText: calendarSystemText,
        onPickDate: onPickDate,
      ),
    );
  }

  @override
  State<NewPurchaseSheet> createState() => _NewPurchaseSheetState();
}

class _NewPurchaseSheetState extends State<NewPurchaseSheet> {
  final _billNoController = TextEditingController();
  final _paidAmountController = TextEditingController();
  final _referenceController = TextEditingController();
  final List<_PurchaseLineDraft> _lines = <_PurchaseLineDraft>[
    _PurchaseLineDraft(),
  ];

  String? _supplierId;
  String? _dateText;
  String? _paymentModeId;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _dateText = widget.initialDateText;
  }

  @override
  void dispose() {
    _billNoController.dispose();
    _paidAmountController.dispose();
    _referenceController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  num _computeSubtotal() {
    return _lines.fold<num>(0, (sum, line) => sum + line.lineTotal);
  }

  void _addLine() {
    setState(() {
      _lines.add(_PurchaseLineDraft());
      _formError = null;
    });
  }

  void _removeLine(int index) {
    if (_lines.length <= 1) return;
    setState(() {
      final removed = _lines.removeAt(index);
      removed.dispose();
      _formError = null;
    });
  }

  Future<void> _handlePickDate() async {
    final picker = widget.onPickDate;
    if (picker == null) return;
    final selected = await picker(context);
    if (selected == null || !mounted) return;
    setState(() => _dateText = selected);
  }

  void _submit() {
    final parsedLines = <NewPurchaseLineFormData>[];
    for (final line in _lines) {
      final itemId = line.itemId?.trim() ?? '';
      final qty = num.tryParse(line.qtyController.text.trim());
      final cost = num.tryParse(line.costController.text.trim());
      if (itemId.isNotEmpty &&
          qty != null &&
          qty > 0 &&
          cost != null &&
          cost >= 0) {
        parsedLines.add(
          NewPurchaseLineFormData(
            itemId: itemId,
            quantity: qty,
            costPerUnit: cost,
          ),
        );
      }
    }

    if (parsedLines.isEmpty) {
      setState(
        () => _formError = 'Add at least one item line with quantity and cost.',
      );
      return;
    }

    final rawPaid = _paidAmountController.text.trim();
    final paidAmount = rawPaid.isEmpty ? null : num.tryParse(rawPaid);
    if (rawPaid.isNotEmpty && (paidAmount == null || paidAmount < 0)) {
      setState(() => _formError = 'Enter a valid paid amount.');
      return;
    }

    Navigator.of(context).pop(
      NewPurchaseFormData(
        supplierId: _supplierId,
        supplierBillNo: _billNoController.text.trim(),
        dateText: _dateText,
        lines: parsedLines,
        paidNowAmount: paidAmount,
        paymentModeId: _paymentModeId,
        paymentReference: _referenceController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final subtotal = _computeSubtotal();

    final validSupplier =
        _supplierId != null &&
            widget.supplierOptions.any((o) => o.value == _supplierId)
        ? _supplierId
        : null;
    final validMode =
        _paymentModeId != null &&
            widget.paymentModeOptions.any((o) => o.value == _paymentModeId)
        ? _paymentModeId
        : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const StockFormSectionHeader(
                  title: 'Supplier & bill',
                  subtitle:
                      "Enter the supplier's bill when goods arrive. Stock goes up at once.",
                  icon: Icons.receipt_long_outlined,
                  tone: StatusTone.info,
                ),
                const AppGap.s12(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final supplierField = AppDropdownField<String>(
                      label: 'Supplier',
                      hintText: 'Pick a supplier',
                      enabled: widget.supplierOptions.isNotEmpty,
                      value: validSupplier,
                      options: widget.supplierOptions,
                      onChanged: (value) => setState(() => _supplierId = value),
                    );
                    final billField = AppTextField(
                      controller: _billNoController,
                      label: "Supplier's bill no.",
                    );

                    if (constraints.maxWidth < 290 || textScale > 1.2) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          supplierField,
                          const AppGap.s12(),
                          billField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: supplierField),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(child: billField),
                      ],
                    );
                  },
                ),
                const AppGap.s12(),
                AppDateFieldShell(
                  label: 'Date',
                  valueText: NepaliDateHelper.formatAdStringAsBsIso(_dateText),
                  secondaryText: widget.calendarSystemText,
                  hintText: 'Empty = today',
                  leadingIcon: Icons.calendar_today_outlined,
                  enabled: widget.onPickDate != null,
                  onTap: _handlePickDate,
                ),
              ],
            ),
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                StockFormSectionHeader(
                  title: 'Items (${_lines.length})',
                  subtitle:
                      'Costs are before VAT. The server works out the exact totals.',
                  icon: Icons.inventory_2_outlined,
                  tone: StatusTone.info,
                ),
                const AppGap.s12(),
                ...List<Widget>.generate(_lines.length, (index) {
                  final line = _lines[index];
                  final validItem =
                      line.itemId != null &&
                          widget.itemOptions.any((o) => o.value == line.itemId)
                      ? line.itemId
                      : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.s12),
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusControl,
                        ),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Line ${index + 1}',
                                  style: (textTheme.labelSmall ??
                                          const TextStyle())
                                      .copyWith(
                                        color: colors.textSubtle,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ),
                              if (line.lineTotal > 0)
                                Text(
                                  '${widget.currencySymbol} ${line.lineTotal.toStringAsFixed(2)}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              if (_lines.length > 1)
                                IconButton(
                                  tooltip: 'Remove line',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: colors.textSecondary,
                                  ),
                                  onPressed: () => _removeLine(index),
                                ),
                            ],
                          ),
                          const AppGap.s8(),
                          AppDropdownField<String>(
                            label: 'Item',
                            hintText: 'Pick an item',
                            enabled: widget.itemOptions.isNotEmpty,
                            value: validItem,
                            options: widget.itemOptions,
                            onChanged: (value) => setState(() {
                              line.itemId = value;
                              _formError = null;
                            }),
                          ),
                          const AppGap.s8(),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final textScale = MediaQuery.textScalerOf(
                                context,
                              ).scale(1);
                              final qtyField = AppTextField(
                                controller: line.qtyController,
                                label: 'Qty',
                                hintText: '1',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d{0,2}'),
                                  ),
                                ],
                                onChanged: (_) =>
                                    setState(() => _formError = null),
                              );
                              final costField = AppTextField(
                                controller: line.costController,
                                label: 'Cost / unit',
                                hintText: '0.00',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d*\.?\d{0,2}'),
                                  ),
                                ],
                                onChanged: (_) =>
                                    setState(() => _formError = null),
                              );

                              if (constraints.maxWidth < 230 ||
                                  textScale > 1.25) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    qtyField,
                                    const AppGap.s8(),
                                    costField,
                                  ],
                                );
                              }
                              return Row(
                                children: <Widget>[
                                  Expanded(child: qtyField),
                                  const SizedBox(width: AppSpacing.s8),
                                  Expanded(child: costField),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: 'Add a line',
                    leadingIcon: Icons.add_rounded,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    onPressed: _addLine,
                  ),
                ),
                const AppGap.s12(),
                const AppDivider(),
                const AppGap.s8(),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s8,
                  runSpacing: 4,
                  children: <Widget>[
                    Text(
                      'Estimated subtotal',
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MoneyText(
                        amount: subtotal,
                        currencySymbol: widget.currencySymbol,
                        style: (textTheme.titleSmall ?? const TextStyle())
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const StockFormSectionHeader(
                  title: 'Paid now (optional)',
                  subtitle:
                      'A payment is also entered in the Day Book as an expense.',
                  icon: Icons.payments_outlined,
                  tone: StatusTone.success,
                ),
                const AppGap.s12(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final amountField = AppTextField(
                      controller: _paidAmountController,
                      label: 'Amount',
                      hintText: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      onChanged: (_) => setState(() => _formError = null),
                    );
                    final howField = AppDropdownField<String>(
                      label: 'How',
                      hintText: 'Mode',
                      enabled: widget.paymentModeOptions.isNotEmpty,
                      value: validMode,
                      options: widget.paymentModeOptions,
                      onChanged: (value) =>
                          setState(() => _paymentModeId = value),
                    );
                    final refField = AppTextField(
                      controller: _referenceController,
                      label: 'Reference',
                    );

                    if (constraints.maxWidth < 320 || textScale > 1.2) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          amountField,
                          const AppGap.s12(),
                          howField,
                          const AppGap.s12(),
                          refField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: amountField),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: howField),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: refField),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          if (_formError != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _formError!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          const AppGap.s20(),
          AppButton(
            label: 'Save purchase',
            isFullWidth: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
