import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/reports_view_models.dart';
import 'report_detail_page.dart';

export '../data/reports_view_models.dart';

/// Pure presentation Reports catalog hub for mobile.
///
/// Zero static/mock report definitions and zero API calls — all groups, items,
/// and callbacks are supplied by the caller.
class ReportsPage extends StatefulWidget {
  const ReportsPage({
    this.title = 'Reports',
    this.subtitle =
        'Choose a report to review period totals and export to Excel or PDF.',
    this.groups = const <ReportGroupViewModel>[],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onReportTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<ReportGroupViewModel> groups;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final ValueChanged<ReportCatalogItem>? onReportTap;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ReportGroupViewModel> _filteredGroups() {
    final needle = _query.trim().toLowerCase();
    if (needle.isEmpty) return widget.groups;

    final filtered = <ReportGroupViewModel>[];
    for (final group in widget.groups) {
      final groupMatches = group.title.toLowerCase().contains(needle);
      final items = groupMatches
          ? group.items
          : group.items
                .where(
                  (item) =>
                      item.title.toLowerCase().contains(needle) ||
                      item.subtitle.toLowerCase().contains(needle),
                )
                .toList(growable: false);
      if (items.isNotEmpty) {
        filtered.add(
          ReportGroupViewModel(
            id: group.id,
            title: group.title,
            items: items,
          ),
        );
      }
    }
    return filtered;
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  void _openReport(ReportCatalogItem item) {
    if (widget.onReportTap != null) {
      widget.onReportTap!(item);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReportDetailPage(
          title: item.title,
          description: item.subtitle,
        ),
      ),
    );
  }

  IconData _groupIcon(String groupId) {
    return switch (groupId.trim().toLowerCase()) {
      'patients' => Icons.people_outline_rounded,
      'clinical' => Icons.medical_information_outlined,
      'appointments' => Icons.event_note_outlined,
      'finance' => Icons.account_balance_wallet_outlined,
      'staff' => Icons.badge_outlined,
      'referrals' => Icons.share_outlined,
      'stock' => Icons.inventory_2_outlined,
      _ => Icons.bar_chart_rounded,
    };
  }

  StatusTone _groupTone(String groupId) {
    return switch (groupId.trim().toLowerCase()) {
      'patients' => StatusTone.info,
      'clinical' => StatusTone.success,
      'appointments' => StatusTone.info,
      'finance' => StatusTone.warning,
      'staff' => StatusTone.neutral,
      'referrals' => StatusTone.success,
      'stock' => StatusTone.warning,
      _ => StatusTone.info,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final groups = _filteredGroups();

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: widget.title == 'Reports' ? s.reportsTitle : widget.title,
      ),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s32,
          ),
          children: <Widget>[
            if (widget.subtitle.isNotEmpty) ...<Widget>[
              Text(
                widget.subtitle.startsWith('Choose a report to review')
                    ? s.reportsSubtitle
                    : widget.subtitle,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const AppGap.s16(),
            ],
            if (widget.groups.isNotEmpty) ...<Widget>[
              AppSearchField(
                controller: _searchController,
                hintText: s.searchReports,
                clearTooltip: s.clearSearch,
                onChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              const AppGap.s20(),
            ],
            if (widget.isLoading)
              const Column(
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 48),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 120),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 120),
                ],
              )
            else if (widget.errorMessage != null)
              ErrorView(
                title: s.couldNotLoadReports,
                message: widget.errorMessage!,
                retryLabel: s.retry,
                onRetry: widget.onRetry,
              )
            else if (groups.isEmpty)
              EmptyState(
                icon: Icons.bar_chart_rounded,
                title: _query.trim().isNotEmpty
                    ? s.noMatchingReports
                    : s.noReportsLoadedYet,
                message: _query.trim().isNotEmpty
                    ? s.tryDifferentKeyword
                    : s.noReportsLoadedMessage,
              )
            else
              ...List<Widget>.generate(groups.length, (groupIndex) {
                final group = groups[groupIndex];
                final tone = _groupTone(group.id);
                final toneColors = colors.status(tone);

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: groupIndex < groups.length - 1
                        ? AppSpacing.s20
                        : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: toneColors.fill,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                _groupIcon(group.id),
                                size: 15,
                                color: toneColors.text,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Expanded(
                              child: Text(
                                group.title.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: (textTheme.labelMedium ??
                                        const TextStyle())
                                    .copyWith(
                                      color: colors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                    ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Text(
                              '${group.items.length}',
                              style: AppTextStyles.tabular(
                                (textTheme.labelSmall ?? const TextStyle())
                                    .copyWith(
                                      color: colors.textSubtle,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List<Widget>.generate(group.items.length, (
                            itemIndex,
                          ) {
                            final item = group.items[itemIndex];
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                InkWell(
                                  onTap: () => _openReport(item),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s16,
                                      vertical: AppSpacing.s12,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                item.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: (textTheme.titleSmall ??
                                                        const TextStyle())
                                                    .copyWith(
                                                      color: colors.textPrimary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              if (item
                                                  .subtitle
                                                  .isNotEmpty) ...<Widget>[
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.subtitle,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: (textTheme.bodySmall ??
                                                          const TextStyle())
                                                      .copyWith(
                                                        color: colors
                                                            .textSecondary,
                                                      ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.s8),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 20,
                                          color: colors.textSubtle,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (itemIndex < group.items.length - 1)
                                  const AppDivider(),
                              ],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
