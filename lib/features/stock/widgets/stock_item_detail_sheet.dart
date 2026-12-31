import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_api_service.dart';
import '../data/stock_model.dart';
import 'add_stock_item_sheet.dart';

class StockItemDetailSheet extends StatefulWidget {
  const StockItemDetailSheet({
    required this.itemId,
    required this.itemName,
    required this.apiService,
    required this.categoryOptions,
    required this.taxOptions,
    required this.branches,
    this.currencySymbol = 'Rs.',
    this.onChanged,
    super.key,
  });

  final String itemId;
  final String itemName;
  final StockApiService apiService;
  final List<AppDropdownOption<String>> categoryOptions;
  final List<AppDropdownOption<String>> taxOptions;
  final List<StockBranchModel> branches;
  final String currencySymbol;
  final VoidCallback? onChanged;

  static Future<void> show(
    BuildContext context, {
    required String itemId,
    required String itemName,
    required StockApiService apiService,
    required List<AppDropdownOption<String>> categoryOptions,
    required List<AppDropdownOption<String>> taxOptions,
    required List<StockBranchModel> branches,
    String currencySymbol = 'Rs.',
    VoidCallback? onChanged,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: itemName.isNotEmpty ? itemName : 'Item details',
      showCloseButton: true,
      builder: (_) => StockItemDetailSheet(
        itemId: itemId,
        itemName: itemName,
        apiService: apiService,
        categoryOptions: categoryOptions,
        taxOptions: taxOptions,
        branches: branches,
        currencySymbol: currencySymbol,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<StockItemDetailSheet> createState() => _StockItemDetailSheetState();
}

class _StockItemDetailSheetState extends State<StockItemDetailSheet> {
  static const List<AppDropdownOption<String>> _kAdjustReasons =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(
          value: 'count',
          label: 'Stock count correction',
        ),
        AppDropdownOption<String>(value: 'damaged', label: 'Damaged'),
        AppDropdownOption<String>(value: 'expired', label: 'Expired'),
        AppDropdownOption<String>(value: 'lost', label: 'Lost'),
        AppDropdownOption<String>(value: 'other', label: 'Other'),
      ];

  StockItemDetailModel? _detail;
  List<StockMovementModel> _movements = const <StockMovementModel>[];
  bool _loading = true;
  String? _error;
  bool _busy = false;
  bool _showOpeningForm = false;
  bool _showAdjustForm = false;

  String? _openingBranchId;
  final _openingQtyController = TextEditingController();
  final _openingCostController = TextEditingController();
  String? _openingError;

  String? _adjustBranchId;
  String _adjustReason = 'count';
  bool _adjustByCounted = true;
  final _adjustValueController = TextEditingController();
  final _adjustNoteController = TextEditingController();
  String? _adjustError;

  @override
  void initState() {
    super.initState();
    final defaultBranch = widget.branches.isNotEmpty
        ? widget.branches.first.id
        : null;
    _openingBranchId = defaultBranch;
    _adjustBranchId = defaultBranch;
    _load();
  }

  @override
  void dispose() {
    _openingQtyController.dispose();
    _openingCostController.dispose();
    _adjustValueController.dispose();
    _adjustNoteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final detail = await widget.apiService.fetchItemDetail(widget.itemId);
      List<StockMovementModel> movements = const <StockMovementModel>[];
      try {
        movements = await widget.apiService.fetchItemMovements(
          id: widget.itemId,
        );
      } catch (_) {
        // Keep detail visible even if movements ledger fails to load.
      }
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _movements = movements;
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
        _error = 'Unable to load item details.';
      });
    }
  }

  String _taxLabel(String code) {
    final match = widget.taxOptions.where((o) => o.value == code).firstOrNull;
    return match?.label ?? code;
  }

  Future<void> _handleEdit() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final formData = await AddStockItemSheet.show(
      context,
      title: 'Edit item',
      submitLabel: 'Save changes',
      categoryOptions: widget.categoryOptions,
      taxOptions: widget.taxOptions,
      currencySymbol: widget.currencySymbol,
      initialName: detail.name,
      initialSku: detail.sku,
      initialCategoryId: detail.category.isNotEmpty ? detail.category : null,
      initialUnit: detail.unit,
      initialSalePrice: detail.salePrice,
      initialTaxId: detail.taxType.isNotEmpty ? detail.taxType : null,
      initialLowStockAt: detail.reorderLevel.toInt(),
      initialSoldToPatients: detail.forSale,
      initialUsedInTreatment: detail.useInTreatment,
      initialNotes: detail.notes,
    );
    if (formData == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.apiService.updateItem(
        id: detail.id,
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
      AppSnackbar.success(context, message: 'Item updated.');
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to update item.');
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
      await widget.apiService.updateItem(id: detail.id, active: nextActive);
      if (!mounted) return;
      AppSnackbar.success(
        context,
        message: nextActive ? 'Item activated.' : 'Item deactivated.',
      );
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to update item status.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitOpening() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final branchId = _openingBranchId?.trim() ?? '';
    final qty = num.tryParse(_openingQtyController.text.trim());
    final cost = num.tryParse(_openingCostController.text.trim());

    if (branchId.isEmpty) {
      setState(() => _openingError = 'Select a branch.');
      return;
    }
    if (qty == null || qty <= 0) {
      setState(() => _openingError = 'Enter a valid quantity greater than 0.');
      return;
    }
    if (cost == null || cost < 0) {
      setState(() => _openingError = 'Enter a valid unit cost.');
      return;
    }

    setState(() {
      _busy = true;
      _openingError = null;
    });
    try {
      final movement = await widget.apiService.setOpeningStock(
        id: detail.id,
        branchId: branchId,
        qty: qty,
        cost: cost,
      );
      if (!mounted) return;
      _openingQtyController.clear();
      _openingCostController.clear();
      setState(() {
        _showOpeningForm = false;
        _busy = false;
      });
      final label = movement.kindLabel.isNotEmpty
          ? '${movement.kindLabel} recorded.'
          : 'Opening stock recorded.';
      AppSnackbar.success(context, message: label);
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _openingError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _openingError = 'Unable to record opening stock.';
      });
    }
  }

  Future<void> _submitAdjust() async {
    final detail = _detail;
    if (detail == null || _busy) return;

    final branchId = _adjustBranchId?.trim() ?? '';
    final parsedValue = num.tryParse(_adjustValueController.text.trim());

    if (branchId.isEmpty) {
      setState(() => _adjustError = 'Select a branch.');
      return;
    }
    if (parsedValue == null) {
      setState(() => _adjustError = 'Enter a valid number.');
      return;
    }
    if (_adjustByCounted && parsedValue < 0) {
      setState(() => _adjustError = 'Counted stock cannot be negative.');
      return;
    }
    if (!_adjustByCounted && parsedValue == 0) {
      setState(() => _adjustError = 'Change quantity cannot be 0.');
      return;
    }

    setState(() {
      _busy = true;
      _adjustError = null;
    });
    try {
      final movement = await widget.apiService.adjustItemStock(
        id: detail.id,
        branchId: branchId,
        reason: _adjustReason,
        note: _adjustNoteController.text,
        qty: _adjustByCounted ? null : parsedValue,
        counted: _adjustByCounted ? parsedValue : null,
      );
      if (!mounted) return;
      _adjustValueController.clear();
      _adjustNoteController.clear();
      setState(() {
        _showAdjustForm = false;
        _busy = false;
      });
      final label = movement.reasonLabel.isNotEmpty
          ? 'Adjusted (${movement.reasonLabel}).'
          : 'Stock adjusted.';
      AppSnackbar.success(context, message: label);
      widget.onChanged?.call();
      await _load();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _adjustError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _adjustError = 'Unable to adjust stock.';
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
            SkeletonBox(width: double.infinity, height: 96),
          ],
        ),
      );
    }

    if (_error != null) {
      return ErrorView(
        title: 'Could not load item',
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
        _openingBranchId != null &&
            branchOptions.any((o) => o.value == _openingBranchId)
        ? _openingBranchId
        : null;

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
              if (detail.forSale)
                const StatusBadge(label: 'For sale', tone: StatusTone.info),
              if (detail.useInTreatment)
                const StatusBadge(
                  label: 'Treatment use',
                  tone: StatusTone.neutral,
                ),
            ],
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _DetailRow(
                  label: 'In stock',
                  value: '${detail.qty} ${detail.unit}'.trim(),
                ),
                const SizedBox(height: 6),
                _DetailRow(label: 'Category', value: detail.categoryName),
                if (detail.sku.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  _DetailRow(label: 'SKU', value: detail.sku),
                ],
                const SizedBox(height: 6),
                _DetailRow(
                  label: 'Sale price',
                  value:
                      '${widget.currencySymbol} ${detail.salePrice.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 6),
                _DetailRow(
                  label: 'Cost price',
                  value:
                      '${widget.currencySymbol} ${detail.costPrice.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 6),
                _DetailRow(label: 'Tax', value: _taxLabel(detail.taxType)),
                const SizedBox(height: 6),
                _DetailRow(
                  label: 'Reorder at',
                  value: detail.reorderLevel.toString(),
                ),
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
          const AppGap.s16(),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              AppButton(
                label: 'Edit item',
                leadingIcon: Icons.edit_outlined,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: _busy ? null : _handleEdit,
              ),
              AppButton(
                label: _showOpeningForm ? 'Hide opening stock' : 'Opening stock',
                leadingIcon: Icons.inventory_outlined,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _showOpeningForm = !_showOpeningForm;
                        if (_showOpeningForm) _showAdjustForm = false;
                        _openingError = null;
                      }),
              ),
              AppButton(
                label: _showAdjustForm ? 'Hide adjust' : 'Adjust stock',
                leadingIcon: Icons.tune_rounded,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _showAdjustForm = !_showAdjustForm;
                        if (_showAdjustForm) _showOpeningForm = false;
                        _adjustError = null;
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
          if (_showOpeningForm) ...<Widget>[
            const AppGap.s16(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Opening stock',
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Only before any other stock entry at the selected branch.',
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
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
                      onChanged: (v) => setState(() => _openingBranchId = v),
                    ),
                    const AppGap.s12(),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1);
                      final qtyField = AppTextField(
                        controller: _openingQtyController,
                        label: 'Qty',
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
                      );
                      final costField = AppTextField(
                        controller: _openingCostController,
                        label: 'Unit cost',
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
                      );
                      if (constraints.maxWidth < 260 || textScale > 1.2) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  if (_openingError != null) ...<Widget>[
                    const AppGap.s8(),
                    Text(
                      _openingError!,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.danger.text),
                    ),
                  ],
                  const AppGap.s12(),
                  AppButton(
                    label: _busy ? 'Saving...' : 'Record opening stock',
                    isFullWidth: true,
                    onPressed: _busy ? null : _submitOpening,
                  ),
                ],
              ),
            ),
          ],
          if (_showAdjustForm) ...<Widget>[
            const AppGap.s16(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'Adjust stock',
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Correct stock count or record damaged, expired, or lost items.',
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const AppGap.s12(),
                  if (branchOptions.isNotEmpty) ...<Widget>[
                    AppDropdownField<String>(
                      label: 'Branch',
                      isRequired: true,
                      enabled: !_busy,
                      value:
                          _adjustBranchId != null &&
                              branchOptions.any(
                                (o) => o.value == _adjustBranchId,
                              )
                          ? _adjustBranchId
                          : null,
                      options: branchOptions,
                      onChanged: (v) => setState(() => _adjustBranchId = v),
                    ),
                    const AppGap.s12(),
                  ],
                  AppDropdownField<String>(
                    label: 'Reason',
                    isRequired: true,
                    enabled: !_busy,
                    value: _adjustReason,
                    options: _kAdjustReasons,
                    onChanged: (v) {
                      if (v != null) setState(() => _adjustReason = v);
                    },
                  ),
                  const AppGap.s12(),
                  AppSegmentedButton<bool>(
                    selectedValue: _adjustByCounted,
                    onChanged: (v) => setState(() {
                      _adjustByCounted = v;
                      _adjustError = null;
                    }),
                    options: const <AppSegmentOption<bool>>[
                      AppSegmentOption<bool>(value: true, label: 'Counted qty'),
                      AppSegmentOption<bool>(
                        value: false,
                        label: 'Change (+/-)',
                      ),
                    ],
                  ),
                  const AppGap.s12(),
                  AppTextField(
                    controller: _adjustValueController,
                    label: _adjustByCounted ? 'Counted quantity' : 'Change qty',
                    hintText: _adjustByCounted ? 'e.g. 50' : 'e.g. -2 or 5',
                    isRequired: true,
                    enabled: !_busy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(
                          _adjustByCounted
                              ? r'^\d*\.?\d{0,2}'
                              : r'^-?\d*\.?\d{0,2}',
                        ),
                      ),
                    ],
                  ),
                  const AppGap.s12(),
                  AppMultilineField(
                    controller: _adjustNoteController,
                    label: 'Note',
                    minLines: 2,
                    maxLines: 3,
                    showCounter: false,
                  ),
                  if (_adjustError != null) ...<Widget>[
                    const AppGap.s8(),
                    Text(
                      _adjustError!,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.danger.text),
                    ),
                  ],
                  const AppGap.s12(),
                  AppButton(
                    label: _busy ? 'Saving...' : 'Record adjustment',
                    isFullWidth: true,
                    onPressed: _busy ? null : _submitAdjust,
                  ),
                ],
              ),
            ),
          ],
          const AppGap.s20(),
          Text(
            'STOCK MOVEMENTS',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s8(),
          if (_movements.isEmpty)
            Text(
              'No stock movements recorded yet.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(_movements.length, (index) {
                  final movement = _movements[index];
                  final isNegative = movement.qty < 0;
                  final qtyText =
                      '${isNegative ? '' : '+'}${movement.qty.toStringAsFixed(movement.qty % 1 == 0 ? 0 : 2)}';
                  final metaParts = <String>[
                    if (movement.dateBs.isNotEmpty)
                      movement.dateBs
                    else if (movement.date.isNotEmpty)
                      movement.date,
                    if (movement.branchName.isNotEmpty) movement.branchName,
                    if (movement.by.isNotEmpty) movement.by,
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    movement.kindLabel.isNotEmpty
                                        ? movement.kindLabel
                                        : movement.kind,
                                    maxLines: 1,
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
                                  child: Text(
                                    qtyText,
                                    style: AppTextStyles.tabular(
                                      (textTheme.bodyMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: isNegative
                                                ? colors.danger.text
                                                : colors.success.text,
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
                                  'Balance: ${movement.balance.toStringAsFixed(movement.balance % 1 == 0 ? 0 : 2)}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                                Text(
                                  'Cost: ${widget.currencySymbol} ${movement.unitCost.toStringAsFixed(2)}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                            if (movement.reasonLabel.isNotEmpty ||
                                movement.note.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                <String>[
                                  if (movement.reasonLabel.isNotEmpty)
                                    movement.reasonLabel,
                                  if (movement.note.isNotEmpty) movement.note,
                                ].join(' · '),
                                style: (textTheme.bodySmall ??
                                        const TextStyle())
                                    .copyWith(color: colors.textSecondary),
                              ),
                            ],
                            if (metaParts.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                metaParts,
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(color: colors.textSubtle),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (index < _movements.length - 1) const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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
