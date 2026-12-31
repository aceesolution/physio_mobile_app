import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';

class ReferralsTopTab extends StatelessWidget {
  const ReferralsTopTab({
    required this.monthOptions,
    required this.yearOptions,
    required this.topReferrers,
    required this.onRefresh,
    this.selectedMonthId,
    this.selectedYearId,
    this.onMonthChanged,
    this.onYearChanged,
    this.currencySymbol = 'Rs.',
    this.emptyTitle = 'No referrals for this period.',
    this.footnoteText =
        'Counts the referrals made in the month and where they are now. "Came" = started treatment or discharged. "Collected" = paid on bills issued in the month to patients the doctor referred.',
    super.key,
  });

  final List<AppDropdownOption<String>> monthOptions;
  final String? selectedMonthId;
  final List<AppDropdownOption<String>> yearOptions;
  final String? selectedYearId;
  final ValueChanged<String?>? onMonthChanged;
  final ValueChanged<String?>? onYearChanged;
  final List<TopReferrerItem> topReferrers;
  final RefreshCallback onRefresh;
  final String currencySymbol;
  final String emptyTitle;
  final String footnoteText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);

    final validMonth =
        selectedMonthId != null &&
            monthOptions.any((o) => o.value == selectedMonthId)
        ? selectedMonthId
        : null;
    final validYear =
        selectedYearId != null &&
            yearOptions.any((o) => o.value == selectedYearId)
        ? selectedYearId
        : null;

    return RefreshIndicator(
      color: colors.brandPrimary,
      backgroundColor: colors.surface,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s16,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        children: <Widget>[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final monthField = AppDropdownField<String>(
                  hintText: s.month,
                  enabled: monthOptions.isNotEmpty && onMonthChanged != null,
                  value: validMonth,
                  options: monthOptions,
                  onChanged: onMonthChanged,
                );
                final yearField = AppDropdownField<String>(
                  hintText: s.year,
                  enabled: yearOptions.isNotEmpty && onYearChanged != null,
                  value: validYear,
                  options: yearOptions,
                  onChanged: onYearChanged,
                );

                if (constraints.maxWidth < 250 || textScale > 1.2) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[monthField, const AppGap.s8(), yearField],
                  );
                }

                return Row(
                  children: <Widget>[
                    Expanded(flex: 3, child: monthField),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(flex: 2, child: yearField),
                  ],
                );
              },
            ),
          ),
          const AppGap.s16(),
          if (topReferrers.isEmpty)
            Text(
              emptyTitle == 'No referrals for this period.'
                  ? s.noReferralsForPeriod
                  : emptyTitle,
              style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(topReferrers.length, (index) {
                  final item = topReferrers[index];
                  final subtitleParts = <String>[
                    if (item.specialty.isNotEmpty) item.specialty,
                    if (item.hospital.isNotEmpty) item.hospital,
                  ];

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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        item.doctorName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            (textTheme.titleSmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                      ),
                                      if (subtitleParts.isNotEmpty) ...<Widget>[
                                        const SizedBox(height: 2),
                                        Text(
                                          subtitleParts.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              (textTheme.bodySmall ??
                                                      const TextStyle())
                                                  .copyWith(
                                                    color: colors.textSecondary,
                                                  ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: MoneyText(
                                      amount: item.collectedAmount,
                                      currencySymbol: currencySymbol,
                                      showDecimals: false,
                                      style:
                                          (textTheme.titleSmall ??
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
                            const AppGap.s8(),
                            Wrap(
                              spacing: AppSpacing.s12,
                              runSpacing: 4,
                              children: <Widget>[
                                Text(
                                  '${s.referralsTitle}: ${item.referralsCount}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                                Text(
                                  '${s.cameLabel}: ${item.cameCount}',
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                                if (item.waitingCount != null)
                                  Text(
                                    '${s.waitingLabel}: ${item.waitingCount}',
                                    style: AppTextStyles.tabular(
                                      (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ),
                                if (item.dischargedCount != null)
                                  Text(
                                    '${s.dischargedLabel}: ${item.dischargedCount}',
                                    style: AppTextStyles.tabular(
                                      (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ),
                                if (item.droppedCount != null)
                                  Text(
                                    '${s.droppedLabel}: ${item.droppedCount}',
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
                          ],
                        ),
                      ),
                      if (index < topReferrers.length - 1) const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
          if (footnoteText.isNotEmpty) ...<Widget>[
            const AppGap.s12(),
            Text(
              footnoteText,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
