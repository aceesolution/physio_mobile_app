import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/billing_view_models.dart';

/// Pure presentation issued invoice detail screen.
///
/// Zero static/mocked data and zero API calls — all invoice details and
/// callbacks are supplied by the caller.
class BillDetailPage extends StatelessWidget {
  const BillDetailPage({
    this.detail,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onPrintTap,
    this.onPdfTap,
    this.onSendSmsTap,
    this.onCreditNoteTap,
    super.key,
  });

  final BillingBillDetail? detail;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onPrintTap;
  final VoidCallback? onPdfTap;
  final VoidCallback? onSendSmsTap;
  final VoidCallback? onCreditNoteTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final bill = detail;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: bill?.invoiceNumber ?? s.billDetailTitle),
      body: isLoading
          ? const Padding(
              padding: EdgeInsets.all(AppSpacing.pageMargin),
              child: Column(
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 100),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 160),
                ],
              ),
            )
          : errorMessage != null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: ErrorView(
                title: s.couldNotLoadBill,
                message: errorMessage!,
                retryLabel: s.retry,
                onRetry: onRetry,
              ),
            )
          : bill == null
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.pageMargin),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: s.noBillSelected,
                message: s.noBillSelectedMessage,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageMargin,
                AppSpacing.s16,
                AppSpacing.pageMargin,
                AppSpacing.s32,
              ),
              children: <Widget>[
                // Header info card
                AppCard(
                  dense: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppAvatar(
                        name: bill.patientName,
                        size: AppAvatarSize.md,
                      ),
                      const SizedBox(width: AppSpacing.s12),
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
                                  bill.invoiceNumber,
                                  style: AppTextStyles.tabular(
                                    (textTheme.titleSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                StatusBadge(
                                  label: bill.statusLabel,
                                  tone: bill.statusTone,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bill.patientName,
                              style: (textTheme.bodyMedium ?? const TextStyle())
                                  .copyWith(
                                    color: colors.brandPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            if (bill.patientCode.isNotEmpty ||
                                bill.patientPhone.isNotEmpty)
                              Text(
                                <String>[
                                  if (bill.patientCode.isNotEmpty)
                                    bill.patientCode,
                                  if (bill.patientPhone.isNotEmpty)
                                    bill.patientPhone,
                                ].join(' · '),
                                style: AppTextStyles.tabular(
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(color: colors.textSecondary),
                                ),
                              ),
                            if (bill.metaText.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                bill.metaText,
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(color: colors.textSubtle),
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
                      _DetailSectionHeader(
                        icon: Icons.receipt_long_outlined,
                        label: s.items,
                        tone: StatusTone.info,
                      ),
                      const AppGap.s8(),
                      if (bill.items.isEmpty)
                        Text(
                          s.noItems,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        )
                      else
                        ...List<Widget>.generate(bill.items.length, (idx) {
                          final line = bill.items[idx];
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: idx > 0
                                ? BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: colors.border),
                                    ),
                                  )
                                : null,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  spacing: AppSpacing.s8,
                                  runSpacing: 2,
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
                                      line.amountText,
                                      style: AppTextStyles.tabular(
                                        (textTheme.labelLarge ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  <String>[
                                    s.qtyLabel(line.qtyText),
                                    s.rateLabel(line.rateText),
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
                          );
                        }),
                    ],
                  ),
                ),
                const AppGap.s12(),

                // Payments card
                AppCard(
                  dense: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _DetailSectionHeader(
                        icon: Icons.payments_outlined,
                        label: s.payments,
                        tone: StatusTone.success,
                      ),
                      const AppGap.s8(),
                      if (bill.payments.isEmpty)
                        Text(
                          s.noPaymentsRecorded,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        )
                      else
                        ...List<Widget>.generate(bill.payments.length, (idx) {
                          final pay = bill.payments[idx];
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: idx > 0
                                ? BoxDecoration(
                                    border: Border(
                                      top: BorderSide(color: colors.border),
                                    ),
                                  )
                                : null,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        pay.modeLabel,
                                        style:
                                            (textTheme.bodyMedium ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                      ),
                                      if (pay.metaText.isNotEmpty)
                                        Text(
                                          pay.metaText,
                                          style: AppTextStyles.tabular(
                                            (textTheme.labelSmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSubtle,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Text(
                                  pay.amountText,
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelLarge ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
                const AppGap.s12(),

                // Totals & Actions card
                AppCard(
                  dense: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ...bill.summaryRows.map(
                        (row) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  row.label,
                                  style:
                                      (textTheme.bodySmall ?? const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Text(
                                row.value,
                                style: AppTextStyles.tabular(
                                  (textTheme.bodySmall ?? const TextStyle())
                                      .copyWith(
                                        color: row.isNegative
                                            ? colors.textSecondary
                                            : colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const AppGap.s8(),
                      Divider(height: 1, color: colors.border),
                      const AppGap.s8(),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: 2,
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
                            bill.totalText,
                            style: AppTextStyles.tabular(
                              (textTheme.titleMedium ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      if (bill.paidText.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                s.paid,
                                style:
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                              ),
                            ),
                            Text(
                              bill.paidText,
                              style: AppTextStyles.tabular(
                                (textTheme.bodySmall ?? const TextStyle())
                                    .copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (bill.balanceLabel.isNotEmpty) ...<Widget>[
                        const AppGap.s8(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s8,
                          ),
                          decoration: BoxDecoration(
                            color: bill.isFullyPaid
                                ? colors.success.fill
                                : colors.danger.fill,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusControl,
                            ),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.s8,
                            runSpacing: 2,
                            children: <Widget>[
                              Text(
                                bill.balanceLabel,
                                style:
                                    (textTheme.labelMedium ?? const TextStyle())
                                        .copyWith(
                                          color: bill.isFullyPaid
                                              ? colors.success.text
                                              : colors.danger.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                              ),
                              if (bill.balanceText.isNotEmpty)
                                Text(
                                  bill.balanceText,
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelMedium ?? const TextStyle())
                                        .copyWith(
                                          color: bill.isFullyPaid
                                              ? colors.success.text
                                              : colors.danger.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (bill.amountInWords.isNotEmpty) ...<Widget>[
                        const AppGap.s8(),
                        Text(
                          bill.amountInWords,
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .copyWith(color: colors.textSubtle),
                        ),
                      ],
                      const AppGap.s16(),
                      AppButton(
                        label: s.print,
                        leadingIcon: Icons.print_outlined,
                        isFullWidth: true,
                        onPressed: onPrintTap,
                      ),
                      const AppGap.s8(),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textScale = MediaQuery.textScalerOf(
                            context,
                          ).scale(1);
                          final stack =
                              constraints.maxWidth < 260 || textScale > 1.2;
                          final pdfBtn = AppButton(
                            label: s.pdf,
                            variant: AppButtonVariant.secondary,
                            isFullWidth: true,
                            onPressed: onPdfTap,
                          );
                          final smsBtn = AppButton(
                            label: s.sendSms,
                            variant: AppButtonVariant.secondary,
                            isFullWidth: true,
                            onPressed: onSendSmsTap,
                          );
                          if (stack) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                pdfBtn,
                                const AppGap.s8(),
                                smsBtn,
                              ],
                            );
                          }
                          return Row(
                            children: <Widget>[
                              Expanded(child: pdfBtn),
                              const SizedBox(width: AppSpacing.s8),
                              Expanded(child: smsBtn),
                            ],
                          );
                        },
                      ),
                      if (onCreditNoteTap != null) ...<Widget>[
                        const AppGap.s8(),
                        Center(
                          child: TextButton(
                            onPressed: onCreditNoteTap,
                            child: Text(
                              s.creditNoteEllipsis,
                              style:
                                  (textTheme.labelMedium ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textSecondary,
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

class _DetailSectionHeader extends StatelessWidget {
  const _DetailSectionHeader({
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
