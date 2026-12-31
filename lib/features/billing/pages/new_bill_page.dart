import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/billing_view_models.dart';

/// Pure presentation Draft / New Bill builder screen.
///
/// Mirrors the Billing draft builder layout in a responsive mobile flow with
/// zero static/mocked records and zero API calls.
class NewBillPage extends StatefulWidget {
  const NewBillPage({
    this.title = 'New bill',
    this.statusLabel = 'Draft',
    this.patientName = '',
    this.patientMeta = '',
    this.priceCategoryOptions = const <AppDropdownOption<String>>[],
    this.selectedPriceCategoryId,
    this.onPriceCategoryChanged,
    this.catalogItemOptions = const <AppDropdownOption<String>>[],
    this.catalogPickerOptions,
    this.onAddCatalogItem,
    this.onAddOtherItemTap,
    this.lines = const <BillingLineItem>[],
    this.onRemoveLine,
    this.discountTypeOptions = const <AppDropdownOption<String>>[],
    this.selectedDiscountTypeId,
    this.onDiscountTypeChanged,
    this.discountController,
    this.discountReasonController,
    this.buyerNameController,
    this.buyerPanController,
    this.subtotalText = '',
    this.discountSummaryText = '',
    this.vatText = '',
    this.totalText = '',
    this.amountInWords = '',
    this.paymentModeOptions = const <AppDropdownOption<String>>[],
    this.payments = const <NewBillPaymentDraft>[],
    this.onAddPaymentSplit,
    this.onFillFullAmount,
    this.fullAmountLabel,
    this.balanceNote = '',
    this.onPaymentModeChanged,
    this.onPaymentAmountChanged,
    this.onRemovePayment,
    this.onIssueBill,
    this.onDiscardDraft,
    this.isSubmitting = false,
    this.initiallyShowBuyerDetails = false,
    super.key,
  });

  final String title;
  final String statusLabel;
  final String patientName;
  final String patientMeta;
  final List<AppDropdownOption<String>> priceCategoryOptions;
  final String? selectedPriceCategoryId;
  final ValueChanged<String?>? onPriceCategoryChanged;
  final List<AppDropdownOption<String>> catalogItemOptions;
  final List<AppPickerOption<String>>? catalogPickerOptions;
  final ValueChanged<String?>? onAddCatalogItem;
  final VoidCallback? onAddOtherItemTap;
  final List<BillingLineItem> lines;
  final ValueChanged<BillingLineItem>? onRemoveLine;
  final List<AppDropdownOption<String>> discountTypeOptions;
  final String? selectedDiscountTypeId;
  final ValueChanged<String?>? onDiscountTypeChanged;
  final TextEditingController? discountController;
  final TextEditingController? discountReasonController;
  final TextEditingController? buyerNameController;
  final TextEditingController? buyerPanController;
  final String subtotalText;
  final String discountSummaryText;
  final String vatText;
  final String totalText;
  final String amountInWords;
  final List<AppDropdownOption<String>> paymentModeOptions;
  final List<NewBillPaymentDraft> payments;
  final VoidCallback? onAddPaymentSplit;
  final VoidCallback? onFillFullAmount;
  final String? fullAmountLabel;
  final String balanceNote;
  final void Function(String paymentId, String? modeId)? onPaymentModeChanged;
  final void Function(String paymentId, String amountText)?
  onPaymentAmountChanged;
  final ValueChanged<String>? onRemovePayment;
  final VoidCallback? onIssueBill;
  final VoidCallback? onDiscardDraft;
  final bool isSubmitting;
  final bool initiallyShowBuyerDetails;

  @override
  State<NewBillPage> createState() => _NewBillPageState();
}

class _NewBillPageState extends State<NewBillPage> {
  late bool _showBuyerDetails;
  final Map<String, TextEditingController> _paymentControllers =
      <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    _showBuyerDetails = widget.initiallyShowBuyerDetails;
    _syncPaymentControllers();
  }

  @override
  void didUpdateWidget(covariant NewBillPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPaymentControllers();
  }

  void _syncPaymentControllers() {
    final activeIds = widget.payments.map((p) => p.id).toSet();
    final staleIds = _paymentControllers.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in staleIds) {
      _paymentControllers.remove(id)?.dispose();
    }
    for (final payment in widget.payments) {
      final ctrl = _paymentControllers.putIfAbsent(
        payment.id,
        () => TextEditingController(text: payment.amountText),
      );
      if (ctrl.text != payment.amountText) {
        ctrl.value = TextEditingValue(
          text: payment.amountText,
          selection: TextSelection.collapsed(offset: payment.amountText.length),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final ctrl in _paymentControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);

    final validCategory =
        widget.selectedPriceCategoryId != null &&
            widget.priceCategoryOptions.any(
              (o) => o.value == widget.selectedPriceCategoryId,
            )
        ? widget.selectedPriceCategoryId
        : null;
    final validDiscountType =
        widget.selectedDiscountTypeId != null &&
            widget.discountTypeOptions.any(
              (o) => o.value == widget.selectedDiscountTypeId,
            )
        ? widget.selectedDiscountTypeId
        : null;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: widget.title == 'New bill' ? s.newBill : widget.title,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s16,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        children: <Widget>[
          // Header patient card
          AppCard(
            dense: true,
            child: Row(
              children: <Widget>[
                if (widget.patientName.isNotEmpty) ...<Widget>[
                  AppAvatar(
                    name: widget.patientName,
                    size: AppAvatarSize.md,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s4,
                        children: <Widget>[
                          Text(
                            widget.patientName.isNotEmpty
                                ? widget.patientName
                                : widget.title,
                            style: (textTheme.titleSmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (widget.statusLabel.isNotEmpty)
                            StatusBadge(
                              label: widget.statusLabel,
                              tone: StatusTone.neutral,
                            ),
                        ],
                      ),
                      if (widget.patientMeta.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          widget.patientMeta,
                          style: AppTextStyles.tabular(
                            (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(color: colors.textSecondary),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s16(),

          // Items card
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stack = constraints.maxWidth < 300 || textScale > 1.2;
                    final title = _BillingSectionHeader(
                      icon: Icons.receipt_long_outlined,
                      label: s.items,
                      tone: StatusTone.info,
                    );
                    final categoryField = AppDropdownField<String>(
                      label: s.priceCategory,
                      hintText: s.selectCategory,
                      enabled:
                          !widget.isSubmitting &&
                          widget.priceCategoryOptions.isNotEmpty &&
                          widget.onPriceCategoryChanged != null,
                      value: validCategory,
                      options: widget.priceCategoryOptions,
                      onChanged: widget.onPriceCategoryChanged,
                    );

                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          title,
                          const AppGap.s12(),
                          categoryField,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(child: title),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(child: categoryField),
                      ],
                    );
                  },
                ),
                const AppGap.s12(),
                AppSelectSheetField<String>(
                  sheetTitle: s.addCatalogItemTitle,
                  searchHint: s.searchCatalogItemHint,
                  emptySearchMessage: s.noMatchingItems,
                  hintText: s.addCatalogItemHint,
                  leadingIcon: Icon(
                    Icons.add_circle_outline_rounded,
                    size: 18,
                    color: colors.brandPrimary,
                  ),
                  enabled:
                      !widget.isSubmitting &&
                      ((widget.catalogPickerOptions?.isNotEmpty ?? false) ||
                          widget.catalogItemOptions.isNotEmpty) &&
                      widget.onAddCatalogItem != null,
                  value: null,
                  options:
                      widget.catalogPickerOptions ??
                      widget.catalogItemOptions
                          .map(
                            (o) => AppPickerOption<String>(
                              value: o.value,
                              label: o.label,
                            ),
                          )
                          .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      widget.onAddCatalogItem?.call(value);
                    }
                  },
                ),
                const AppGap.s8(),
                AppButton(
                  label: s.addOtherItem,
                  variant: AppButtonVariant.secondary,
                  isFullWidth: true,
                  onPressed: widget.isSubmitting
                      ? null
                      : widget.onAddOtherItemTap,
                ),
                if (widget.lines.isNotEmpty) ...<Widget>[
                  const AppGap.s12(),
                  Divider(height: 1, color: colors.border),
                  const AppGap.s8(),
                  ...widget.lines.map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  line.name,
                                  style:
                                      (textTheme.bodyMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                ),
                                Text(
                                  <String>[
                                    s.qtyLabel(line.qtyText),
                                    line.rateText,
                                    if (line.discountText.isNotEmpty)
                                      s.discLabel(line.discountText),
                                  ].join(' · '),
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSubtle),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Text(
                            line.amountText,
                            style: AppTextStyles.tabular(
                              (textTheme.labelLarge ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          if (widget.onRemoveLine != null)
                            IconButton(
                              tooltip: s.removeItem,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              onPressed: widget.isSubmitting
                                  ? null
                                  : () => widget.onRemoveLine!(line),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: colors.textSubtle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const AppGap.s12(),

          // Extra discount & buyer details card
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _BillingSectionHeader(
                  icon: Icons.percent_rounded,
                  label: s.extraDiscount,
                  tone: StatusTone.warning,
                ),
                const AppGap.s12(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stack = constraints.maxWidth < 300 || textScale > 1.2;
                    final typeField = AppDropdownField<String>(
                      label: s.type,
                      hintText: '%',
                      enabled:
                          !widget.isSubmitting &&
                          widget.discountTypeOptions.isNotEmpty &&
                          widget.onDiscountTypeChanged != null,
                      value: validDiscountType,
                      options: widget.discountTypeOptions,
                      onChanged: widget.onDiscountTypeChanged,
                    );
                    final discountField = AppTextField(
                      controller: widget.discountController,
                      label: s.discount,
                      hintText: '0',
                      enabled: !widget.isSubmitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    );

                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          typeField,
                          const AppGap.s8(),
                          discountField,
                        ],
                      );
                    }
                    return Row(
                      children: <Widget>[
                        Expanded(child: typeField),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: discountField),
                      ],
                    );
                  },
                ),
                const AppGap.s12(),
                AppTextField(
                  controller: widget.discountReasonController,
                  label: s.reason,
                  hintText: s.optionalReason,
                  enabled: !widget.isSubmitting,
                ),
                const AppGap.s12(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () =>
                        setState(() => _showBuyerDetails = !_showBuyerDetails),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            _showBuyerDetails
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.add_rounded,
                            size: 16,
                            color: colors.brandPrimary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              s.buyerDetailsToggle,
                              style:
                                  (textTheme.labelMedium ?? const TextStyle())
                                      .copyWith(
                                        color: colors.brandPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_showBuyerDetails) ...<Widget>[
                  const AppGap.s12(),
                  AppTextField(
                    controller: widget.buyerNameController,
                    label: s.companyBuyerName,
                    hintText: s.optional,
                    enabled: !widget.isSubmitting,
                  ),
                  const AppGap.s8(),
                  AppTextField(
                    controller: widget.buyerPanController,
                    label: s.panNumber,
                    hintText: s.optional,
                    enabled: !widget.isSubmitting,
                  ),
                ],
              ],
            ),
          ),
          const AppGap.s12(),

          // Totals & payment summary card
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (widget.discountSummaryText.isNotEmpty ||
                    widget.vatText.isNotEmpty) ...<Widget>[
                  if (widget.subtotalText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              s.subtotal,
                              style:
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                            ),
                          ),
                          Text(
                            widget.subtotalText,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (widget.discountSummaryText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              s.discount,
                              style:
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                            ),
                          ),
                          Text(
                            widget.discountSummaryText,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.danger.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (widget.vatText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              s.vat,
                              style:
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                            ),
                          ),
                          Text(
                            widget.vatText,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Divider(height: 1, color: colors.border),
                  const SizedBox(height: 8),
                ],
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: <Widget>[
                    Text(
                      s.total,
                      style: (textTheme.titleMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      widget.totalText.isNotEmpty ? widget.totalText : '—',
                      style: AppTextStyles.tabular(
                        (textTheme.titleLarge ?? const TextStyle()).copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (widget.amountInWords.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    widget.amountInWords,
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                      color: colors.textSubtle,
                    ),
                  ),
                ],
                const AppGap.s16(),
                Text(
                  s.paymentNow,
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const AppGap.s8(),
                ...widget.payments.map((payment) {
                  final validMode =
                      payment.modeId != null &&
                          widget.paymentModeOptions.any(
                            (o) => o.value == payment.modeId,
                          )
                      ? payment.modeId
                      : null;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final textScale = MediaQuery.textScalerOf(
                          context,
                        ).scale(1);
                        final stack =
                            constraints.maxWidth < 290 || textScale > 1.2;
                        final modeField = AppDropdownField<String>(
                          hintText: s.mode,
                          enabled:
                              !widget.isSubmitting &&
                              widget.paymentModeOptions.isNotEmpty &&
                              widget.onPaymentModeChanged != null,
                          value: validMode,
                          options: widget.paymentModeOptions,
                          onChanged: (modeId) => widget.onPaymentModeChanged
                              ?.call(payment.id, modeId),
                        );
                        final amountController =
                            _paymentControllers[payment.id];
                        final amountField = AppTextField(
                          controller: amountController,
                          hintText: s.amount,
                          enabled: !widget.isSubmitting,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (value) => widget.onPaymentAmountChanged
                              ?.call(payment.id, value),
                        );
                        final removeBtn = widget.onRemovePayment != null
                            ? IconButton(
                                tooltip: s.removePayment,
                                visualDensity: VisualDensity.compact,
                                onPressed: widget.isSubmitting
                                    ? null
                                    : () => widget.onRemovePayment!(payment.id),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: colors.textSubtle,
                                ),
                              )
                            : null;

                        if (stack) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              modeField,
                              const AppGap.s8(),
                              Row(
                                children: <Widget>[
                                  Expanded(child: amountField),
                                  ?removeBtn,
                                ],
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: <Widget>[
                            Expanded(child: modeField),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(child: amountField),
                            ?removeBtn,
                          ],
                        );
                      },
                    ),
                  );
                }),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s4,
                  children: <Widget>[
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: widget.isSubmitting
                          ? null
                          : widget.onAddPaymentSplit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          s.splitPayment,
                          style: (textTheme.labelMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.brandPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    if (widget.fullAmountLabel != null &&
                        widget.fullAmountLabel!.isNotEmpty)
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: widget.isSubmitting
                            ? null
                            : widget.onFillFullAmount,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            widget.fullAmountLabel!,
                            style: AppTextStyles.tabular(
                              (textTheme.labelMedium ?? const TextStyle())
                                  .copyWith(
                                    color: colors.brandPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (widget.balanceNote.isNotEmpty) ...<Widget>[
                  const AppGap.s8(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      color: widget.balanceNote.toLowerCase().contains('fully')
                          ? colors.success.fill
                          : colors.warning.fill,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusControl,
                      ),
                    ),
                    child: Text(
                      widget.balanceNote,
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color:
                              widget.balanceNote.toLowerCase().contains('fully')
                              ? colors.success.text
                              : colors.warning.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                const AppGap.s16(),
                AppButton(
                  label: widget.isSubmitting ? s.issuing : s.issueBill,
                  isFullWidth: true,
                  onPressed: widget.isSubmitting ? null : widget.onIssueBill,
                ),
                const AppGap.s8(),
                Text(
                  s.issueBillNote,
                  textAlign: TextAlign.center,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                  ),
                ),
                if (widget.onDiscardDraft != null) ...<Widget>[
                  const AppGap.s8(),
                  Center(
                    child: TextButton(
                      onPressed: widget.isSubmitting
                          ? null
                          : widget.onDiscardDraft,
                      child: Text(
                        s.discardDraft,
                        style: (textTheme.labelMedium ?? const TextStyle())
                            .copyWith(
                              color: colors.danger.text,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingSectionHeader extends StatelessWidget {
  const _BillingSectionHeader({
    required this.icon,
    required this.label,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: toneColors.fill,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 15, color: toneColors.text),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
