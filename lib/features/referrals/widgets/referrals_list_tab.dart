import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';

class ReferralsListTab extends StatelessWidget {
  const ReferralsListTab({
    required this.filterOptions,
    required this.selectedFilterId,
    required this.referrals,
    required this.onRefresh,
    this.onFilterChanged,
    this.searchController,
    this.searchQuery,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.onAddReferralTap,
    this.onReferralTap,
    this.emptyTitle = 'No referrals here',
    this.emptyMessage =
        'Referrals from doctors, and ones you record at the desk, are listed here.',
    this.searchHint = 'Code, patient, phone or doctor',
    this.addReferralLabel = 'Add referral',
    super.key,
  });

  final List<ReferralFilterOption> filterOptions;
  final String selectedFilterId;
  final ValueChanged<String>? onFilterChanged;
  final List<ReferralListItem> referrals;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final String? searchQuery;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final VoidCallback? onAddReferralTap;
  final ValueChanged<ReferralListItem>? onReferralTap;
  final String emptyTitle;
  final String emptyMessage;
  final String searchHint;
  final String addReferralLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final s = AppStrings.of(context);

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
          if (filterOptions.isNotEmpty) ...<Widget>[
            AppChipGroup<String>.single(
              layout: AppChipGroupLayout.horizontalScroll,
              horizontalPadding: 0,
              selectedValue: selectedFilterId,
              onChanged: onFilterChanged ?? (_) {},
              options: filterOptions
                  .map(
                    (option) => AppChipOption<String>(
                      value: option.id,
                      label: option.label,
                    ),
                  )
                  .toList(growable: false),
            ),
            const AppGap.s12(),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 340 || textScale > 1.2;
              final searchField = AppSearchField(
                controller: searchController,
                hintText: searchHint == 'Code, patient, phone or doctor'
                    ? s.referralSearchHint
                    : searchHint,
                clearTooltip: s.clearSearch,
                onChanged: onSearchChanged,
                onSubmitted: onSearchSubmitted,
                onClear: onClearSearch,
              );
              final addButton = AppButton(
                label: addReferralLabel == 'Add referral'
                    ? s.addReferral
                    : addReferralLabel,
                leadingIcon: Icons.add_rounded,
                isFullWidth: stack,
                onPressed: onAddReferralTap,
              );

              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    searchField,
                    const AppGap.s12(),
                    addButton,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: searchField),
                  const SizedBox(width: AppSpacing.s12),
                  addButton,
                ],
              );
            },
          ),
          const AppGap.s16(),
          if (referrals.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s32,
              ),
              child: EmptyState(
                icon: Icons.send_outlined,
                title: emptyTitle == 'No referrals here'
                    ? s.noReferralsHere
                    : emptyTitle,
                message: emptyMessage.startsWith('Referrals from doctors')
                    ? s.noReferralsMessage
                    : emptyMessage,
              ),
            )
          else
            ...List<Widget>.generate(referrals.length, (index) {
              final item = referrals[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < referrals.length - 1 ? AppSpacing.s12 : 0,
                ),
                child: _ReferralCard(
                  item: item,
                  onTap: onReferralTap != null
                      ? () => onReferralTap!(item)
                      : null,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ReferralCard extends StatelessWidget {
  const _ReferralCard({required this.item, this.onTap});

  final ReferralListItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final metaParts = <String>[
      if (item.code.isNotEmpty) item.code,
      if (item.phone.isNotEmpty) item.phone,
      if (item.dateLabel.isNotEmpty) item.dateLabel,
    ];

    return AppCard(
      dense: true,
      onTap: onTap,
      semanticLabel: item.patientName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  item.patientName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (item.statusLabel.isNotEmpty) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: StatusBadge(
                    label: item.statusLabel,
                    tone: item.statusTone,
                  ),
                ),
              ],
            ],
          ),
          if (metaParts.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              metaParts.join(' · '),
              style: AppTextStyles.tabular(
                (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
          if (item.diagnosis.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            Text(
              item.diagnosis,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
          if (item.doctorName.isNotEmpty || item.unreadCount > 0) ...<Widget>[
            const AppGap.s8(),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s8,
              runSpacing: 4,
              children: <Widget>[
                if (item.doctorName.isNotEmpty)
                  Text(
                    'Ref: ${item.doctorName}',
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                      color: colors.textSubtle,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                if (item.unreadCount > 0)
                  AppBadge(count: item.unreadCount, tone: StatusTone.info),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
