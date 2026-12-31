import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class AddStockItemSheet extends StatefulWidget {
  const AddStockItemSheet({
    this.categoryOptions = const <AppDropdownOption<String>>[],
    this.taxOptions = const <AppDropdownOption<String>>[],
    this.currencySymbol = 'Rs.',
    this.initialName = '',
    this.initialSku = '',
    this.initialCategoryId,
    this.initialUnit = '',
    this.initialSalePrice,
    this.initialTaxId,
    this.initialLowStockAt = 0,
    this.initialSoldToPatients = false,
    this.initialUsedInTreatment = false,
    this.initialNotes = '',
    this.submitLabel = 'Add item',
    super.key,
  });

  final List<AppDropdownOption<String>> categoryOptions;
  final List<AppDropdownOption<String>> taxOptions;
  final String currencySymbol;
  final String initialName;
  final String initialSku;
  final String? initialCategoryId;
  final String initialUnit;
  final num? initialSalePrice;
  final String? initialTaxId;
  final int initialLowStockAt;
  final bool initialSoldToPatients;
  final bool initialUsedInTreatment;
  final String initialNotes;
  final String submitLabel;

  static Future<AddStockItemFormData?> show(
    BuildContext context, {
    String title = 'Add item',
    List<AppDropdownOption<String>> categoryOptions =
        const <AppDropdownOption<String>>[],
    List<AppDropdownOption<String>> taxOptions =
        const <AppDropdownOption<String>>[],
    String currencySymbol = 'Rs.',
    String initialName = '',
    String initialSku = '',
    String? initialCategoryId,
    String initialUnit = '',
    num? initialSalePrice,
    String? initialTaxId,
    int initialLowStockAt = 0,
    bool initialSoldToPatients = false,
    bool initialUsedInTreatment = false,
    String initialNotes = '',
    String submitLabel = 'Add item',
  }) {
    return AppBottomSheet.show<AddStockItemFormData>(
      context,
      title: title,
      showCloseButton: true,
      builder: (_) => AddStockItemSheet(
        categoryOptions: categoryOptions,
        taxOptions: taxOptions,
        currencySymbol: currencySymbol,
        initialName: initialName,
        initialSku: initialSku,
        initialCategoryId: initialCategoryId,
        initialUnit: initialUnit,
        initialSalePrice: initialSalePrice,
        initialTaxId: initialTaxId,
        initialLowStockAt: initialLowStockAt,
        initialSoldToPatients: initialSoldToPatients,
        initialUsedInTreatment: initialUsedInTreatment,
        initialNotes: initialNotes,
        submitLabel: submitLabel,
      ),
    );
  }

  @override
  State<AddStockItemSheet> createState() => _AddStockItemSheetState();
}

class _AddStockItemSheetState extends State<AddStockItemSheet> {
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _unitController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _lowStockController = TextEditingController();
  final _notesController = TextEditingController();

  String? _categoryId;
  String? _taxId;
  bool _soldToPatients = false;
  bool _usedInTreatment = false;

  String? _nameError;
  String? _unitError;
  String? _salePriceError;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName;
    _skuController.text = widget.initialSku;
    _unitController.text = widget.initialUnit;
    if (widget.initialSalePrice != null) {
      _salePriceController.text = widget.initialSalePrice!.toStringAsFixed(2);
    }
    _lowStockController.text = widget.initialLowStockAt.toString();
    _notesController.text = widget.initialNotes;
    _categoryId = widget.initialCategoryId;
    _taxId = widget.initialTaxId;
    _soldToPatients = widget.initialSoldToPatients;
    _usedInTreatment = widget.initialUsedInTreatment;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _unitController.dispose();
    _salePriceController.dispose();
    _lowStockController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final unit = _unitController.text.trim();
    final salePrice = num.tryParse(_salePriceController.text.trim());
    final lowStockAt = int.tryParse(_lowStockController.text.trim()) ?? 0;

    final nameErr = name.isEmpty ? 'Enter item name.' : null;
    final unitErr = unit.isEmpty ? 'Enter unit.' : null;
    final priceErr = (salePrice == null || salePrice < 0)
        ? 'Enter a valid sale price.'
        : null;

    if (nameErr != null || unitErr != null || priceErr != null) {
      setState(() {
        _nameError = nameErr;
        _unitError = unitErr;
        _salePriceError = priceErr;
      });
      return;
    }

    Navigator.of(context).pop(
      AddStockItemFormData(
        name: name,
        sku: _skuController.text.trim(),
        categoryId: _categoryId,
        unit: unit,
        salePrice: salePrice!,
        taxId: _taxId,
        lowStockAt: lowStockAt < 0 ? 0 : lowStockAt,
        soldToPatients: _soldToPatients,
        usedInTreatment: _usedInTreatment,
        notes: _notesController.text.trim(),
      ),
    );
  }

  Widget _responsivePair({required Widget first, required Widget second}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 290 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[first, const AppGap.s12(), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: first),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final validCategory =
        _categoryId != null &&
            widget.categoryOptions.any((o) => o.value == _categoryId)
        ? _categoryId
        : null;
    final validTax =
        _taxId != null && widget.taxOptions.any((o) => o.value == _taxId)
        ? _taxId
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
                  title: 'Item details',
                  subtitle: 'Name, SKU barcode, category and unit.',
                  icon: Icons.inventory_2_outlined,
                  tone: StatusTone.info,
                ),
                const AppGap.s12(),
                _responsivePair(
                  first: AppTextField(
                    controller: _nameController,
                    label: 'Name',
                    isRequired: true,
                    errorText: _nameError,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) {
                      if (_nameError != null) setState(() => _nameError = null);
                    },
                  ),
                  second: AppTextField(
                    controller: _skuController,
                    label: 'SKU / barcode (optional)',
                  ),
                ),
                const AppGap.s12(),
                _responsivePair(
                  first: AppDropdownField<String>(
                    label: 'Category',
                    hintText: '—',
                    enabled: widget.categoryOptions.isNotEmpty,
                    value: validCategory,
                    options: widget.categoryOptions,
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                  second: AppTextField(
                    controller: _unitController,
                    label: 'Unit',
                    hintText: 'pcs',
                    isRequired: true,
                    errorText: _unitError,
                    onChanged: (_) {
                      if (_unitError != null) setState(() => _unitError = null);
                    },
                  ),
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
                  title: 'Pricing & reorder alert',
                  subtitle: 'Sale price before VAT and low stock threshold.',
                  icon: Icons.sell_outlined,
                  tone: StatusTone.success,
                ),
                const AppGap.s12(),
                _responsivePair(
                  first: AppTextField(
                    controller: _salePriceController,
                    label: 'Sale price (before VAT)',
                    hintText: '${widget.currencySymbol} 0.00',
                    isRequired: true,
                    errorText: _salePriceError,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    onChanged: (_) {
                      if (_salePriceError != null) {
                        setState(() => _salePriceError = null);
                      }
                    },
                  ),
                  second: AppDropdownField<String>(
                    label: 'Tax',
                    hintText: 'Select tax',
                    enabled: widget.taxOptions.isNotEmpty,
                    value: validTax,
                    options: widget.taxOptions,
                    onChanged: (value) => setState(() => _taxId = value),
                  ),
                ),
                const AppGap.s12(),
                AppTextField(
                  controller: _lowStockController,
                  label: 'Low stock at',
                  helperText:
                      "Shown as low stock at or below this. 0 = don't warn.",
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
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
                  title: 'Usage & notes',
                  icon: Icons.tune_rounded,
                  tone: StatusTone.neutral,
                ),
                const AppGap.s8(),
                AppCheckboxTile(
                  title: 'Sold to patients (can go on a bill)',
                  value: _soldToPatients,
                  onChanged: (value) => setState(() => _soldToPatients = value),
                ),
                AppCheckboxTile(
                  title: 'Used up in treatment (tape, gel)',
                  value: _usedInTreatment,
                  onChanged: (value) =>
                      setState(() => _usedInTreatment = value),
                ),
                const AppGap.s8(),
                AppMultilineField(
                  controller: _notesController,
                  label: 'Notes',
                  minLines: 2,
                  maxLines: 4,
                  showCounter: false,
                ),
              ],
            ),
          ),
          const AppGap.s20(),
          AppButton(
            label: widget.submitLabel,
            isFullWidth: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
