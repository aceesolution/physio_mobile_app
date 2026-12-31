import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/billing_view_models.dart';

export '../data/billing_view_models.dart';

/// Billing overview screen under More -> Financial.
///
/// Layout hierarchy (top to bottom):
/// 1. Compact KPI summary strip (Billed / Due — or hidden on Packages)
/// 2. Anchored search bar
/// 3. Animated Day Book-style sliding tab selector (tap OR swipe)
/// 4. Swipeable [PageView] hosting each tab's cached bills/packages list
class BillingPage extends StatefulWidget {
  const BillingPage({
    this.title = 'Billing',
    this.subtitle,
    this.kpiBilledText,
    this.kpiDueText,
    this.kpiBillCount,
    this.kpiHasDue = false,
    this.kpiLeftLabel = 'BILLED',
    this.kpiRightLabel = 'DUE',
    this.kpiLeftMeta,
    this.kpiRightMeta,
    this.selectedTab = BillingTab.today,
    this.onTabChanged,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onNewBillTap,
    this.bills = const <BillingBillItem>[],
    this.packages = const <BillingPackageItem>[],
    this.billsForTab,
    this.isLoadingForTab,
    this.errorForTab,
    this.hasMoreForTab,
    this.isLoadingMoreForTab,
    this.onLoadMoreForTab,
    this.onBillTap,
    this.onPackageTap,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.onLoadMore,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? kpiBilledText;
  final String? kpiDueText;
  final int? kpiBillCount;
  final bool kpiHasDue;
  final String kpiLeftLabel;
  final String kpiRightLabel;
  final String? kpiLeftMeta;
  final String? kpiRightMeta;
  final BillingTab selectedTab;
  final ValueChanged<BillingTab>? onTabChanged;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onNewBillTap;
  final List<BillingBillItem> bills;
  final List<BillingPackageItem> packages;
  final List<BillingBillItem> Function(BillingTab tab)? billsForTab;
  final bool Function(BillingTab tab)? isLoadingForTab;
  final String? Function(BillingTab tab)? errorForTab;
  final bool Function(BillingTab tab)? hasMoreForTab;
  final bool Function(BillingTab tab)? isLoadingMoreForTab;
  final ValueChanged<BillingTab>? onLoadMoreForTab;
  final ValueChanged<BillingBillItem>? onBillTap;
  final ValueChanged<BillingPackageItem>? onPackageTap;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;
  final VoidCallback? onLoadMore;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  late BillingTab _activeTab;
  late final PageController _pageController;
  TextEditingController? _ownedSearchController;
  bool _animatingToTab = false;

  TextEditingController get _searchController =>
      widget.searchController ?? _ownedSearchController!;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.selectedTab;
    _pageController = PageController(initialPage: widget.selectedTab.index);
    if (widget.searchController == null) {
      _ownedSearchController = TextEditingController();
    }
  }

  @override
  void didUpdateWidget(covariant BillingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTab != widget.selectedTab &&
        widget.selectedTab != _activeTab) {
      _activeTab = widget.selectedTab;
      if (_pageController.hasClients) {
        final current = _pageController.page?.round();
        if (current != widget.selectedTab.index) {
          _animatePage(widget.selectedTab.index);
        }
      }
    }
    if (oldWidget.searchController == null && widget.searchController != null) {
      _ownedSearchController?.dispose();
      _ownedSearchController = null;
    } else if (oldWidget.searchController != null &&
        widget.searchController == null) {
      _ownedSearchController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ownedSearchController?.dispose();
    super.dispose();
  }

  Future<void> _animatePage(int index) async {
    _animatingToTab = true;
    try {
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _animatingToTab = false;
    }
  }

  void _selectTab(BillingTab tab) {
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
    widget.onTabChanged?.call(tab);
    if (_pageController.hasClients) {
      _animatePage(tab.index);
    }
  }

  void _handlePageChanged(int index) {
    if (_animatingToTab) return;
    final tab = BillingTab.values[index];
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
    widget.onTabChanged?.call(tab);
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final isPackagesActive = _activeTab == BillingTab.packages;
    final activeLoading =
        widget.isLoadingForTab?.call(_activeTab) ?? widget.isLoading;
    final activeError =
        widget.errorForTab?.call(_activeTab) ?? widget.errorMessage;
    final hasKpiContent =
        widget.kpiBilledText != null || widget.kpiDueText != null;
    final showKpis = hasKpiContent || (activeLoading && activeError == null);

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: s.billingTitle),
      floatingActionButton: widget.onNewBillTap != null
          ? FloatingActionButton.extended(
              onPressed: widget.onNewBillTap,
              backgroundColor: colors.brandPrimary,
              foregroundColor: colors.onBrand,
              elevation: 2,
              highlightElevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                s.newBill,
                style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                  color: colors.onBrand,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.isRefreshing)
            LinearProgressIndicator(
              minHeight: 2,
              color: colors.brandPrimary,
              backgroundColor: colors.hoverSecondary,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.s12,
              AppSpacing.pageMargin,
              AppSpacing.s8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // 1. Compact KPI summary strip (always mounted to prevent layout jump)
                if (showKpis) ...<Widget>[
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1);
                      final stack =
                          constraints.maxWidth < 250 || textScale > 1.5;
                      final leftMeta = widget.kpiLeftMeta ??
                          (isPackagesActive
                              ? s.kpiActiveNow
                              : (widget.kpiBillCount != null
                                    ? (s.isNepali
                                          ? '${widget.kpiBillCount} बिल'
                                          : '${widget.kpiBillCount} ${widget.kpiBillCount == 1 ? 'bill' : 'bills'}')
                                    : ''));
                      final rightMeta = widget.kpiRightMeta ??
                          (isPackagesActive
                              ? s.kpiRemaining
                              : (widget.kpiHasDue
                                    ? s.kpiPending
                                    : s.kpiAllSettled));
                      final billedTile = _BillingKpiCard(
                        label: isPackagesActive
                            ? s.kpiPackages
                            : s.kpiBilled,
                        value: widget.kpiBilledText ?? '—',
                        meta: activeLoading && widget.kpiBilledText == null
                            ? ' '
                            : leftMeta,
                        icon: isPackagesActive
                            ? Icons.layers_outlined
                            : Icons.receipt_long_outlined,
                        tone: StatusTone.info,
                        isPlaceholder:
                            activeLoading && widget.kpiBilledText == null,
                      );
                      final dueTile = _BillingKpiCard(
                        label: isPackagesActive
                            ? s.kpiSessionsLeft
                            : s.kpiDue,
                        value: widget.kpiDueText ?? '—',
                        meta: activeLoading && widget.kpiDueText == null
                            ? ' '
                            : rightMeta,
                        icon: isPackagesActive
                            ? Icons.event_available_outlined
                            : (widget.kpiHasDue
                                  ? Icons.schedule_rounded
                                  : Icons.check_circle_outline_rounded),
                        tone: isPackagesActive
                            ? StatusTone.success
                            : (widget.kpiHasDue
                                  ? StatusTone.danger
                                  : StatusTone.success),
                        emphasizeValue: !isPackagesActive && widget.kpiHasDue,
                        isPlaceholder:
                            activeLoading && widget.kpiDueText == null,
                      );

                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            billedTile,
                            const AppGap.s8(),
                            dueTile,
                          ],
                        );
                      }
                      return Row(
                        children: <Widget>[
                          Expanded(child: billedTile),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(child: dueTile),
                        ],
                      );
                    },
                  ),
                  const AppGap.s12(),
                ] else if (widget.subtitle != null &&
                    widget.subtitle!.isNotEmpty &&
                    !isPackagesActive) ...<Widget>[
                  Text(
                    widget.subtitle!,
                    style: AppTextStyles.tabular(
                      (textTheme.bodySmall ?? const TextStyle()).copyWith(
                        color: colors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const AppGap.s12(),
                ],

                // 2. Anchored search bar
                AppSearchField(
                  controller: _searchController,
                  hintText: isPackagesActive
                      ? s.packageSearchHint
                      : s.billingSearchHint,
                  clearTooltip: s.clearSearch,
                  onChanged: widget.onSearchChanged,
                  onSubmitted: widget.onSearchSubmitted,
                ),
                const AppGap.s12(),

                // 3. Animated Day Book-style sliding tab bar (tap OR swipe!)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final scrollable =
                        constraints.maxWidth < 400 || textScale > 1.1;
                    return AppSegmentedButton<BillingTab>(
                      isScrollable: scrollable,
                      selectedValue: _activeTab,
                      onChanged: _selectTab,
                      options: BillingTab.values
                          .map(
                            (tab) => AppSegmentOption<BillingTab>(
                              value: tab,
                              label: switch (tab) {
                                BillingTab.today => s.tabToday,
                                BillingTab.dues => s.tabDues,
                                BillingTab.drafts => s.tabDrafts,
                                BillingTab.all => s.tabAll,
                                BillingTab.packages => s.tabPackages,
                              },
                            ),
                          )
                          .toList(growable: false),
                    );
                  },
                ),
              ],
            ),
          ),

          // 4. Swipeable PageView synced with the tab slider
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: BillingTab.values.length,
              onPageChanged: _handlePageChanged,
              itemBuilder: (context, index) {
                final tab = BillingTab.values[index];
                return _buildTabPage(context, tab);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabPage(BuildContext context, BillingTab tab) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final isPackages = tab == BillingTab.packages;
    final isLoading = widget.isLoadingForTab?.call(tab) ?? widget.isLoading;
    final errorMessage = widget.errorForTab?.call(tab) ?? widget.errorMessage;
    final bills = widget.billsForTab?.call(tab) ?? widget.bills;
    final hasMore = widget.hasMoreForTab?.call(tab) ?? widget.hasMore;
    final isLoadingMore =
        widget.isLoadingMoreForTab?.call(tab) ?? widget.isLoadingMore;
    final itemCount = isPackages ? widget.packages.length : bills.length;

    return RefreshIndicator(
      color: colors.brandPrimary,
      backgroundColor: colors.surface,
      onRefresh: _handleRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s8,
          AppSpacing.pageMargin,
          widget.onNewBillTap != null ? AppSpacing.s32 + 72 : AppSpacing.s32,
        ),
        children: <Widget>[
          if (!isLoading && errorMessage == null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _listLabel(s, tab),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.labelMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  if (itemCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.hoverSecondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$itemCount',
                        style: AppTextStyles.tabular(
                          (textTheme.labelSmall ?? const TextStyle()).copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (isLoading)
            const Column(
              children: <Widget>[
                SkeletonBox(width: double.infinity, height: 86),
                AppGap.s8(),
                SkeletonBox(width: double.infinity, height: 86),
                AppGap.s8(),
                SkeletonBox(width: double.infinity, height: 86),
              ],
            )
          else if (errorMessage != null)
            ErrorView(
              title: isPackages
                  ? s.couldNotLoadPackages
                  : s.couldNotLoadBills,
              message: errorMessage,
              retryLabel: s.retry,
              onRetry: widget.onRetry,
            )
          else if (isPackages)
            widget.packages.isEmpty
                ? EmptyState(
                    icon: Icons.layers_outlined,
                    title: s.noActivePackages,
                    message: s.noActivePackagesMessage,
                  )
                : Column(
                    children: widget.packages
                        .map(
                          (pkg) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s8,
                            ),
                            child: _PackageCard(
                              item: pkg,
                              onTap: widget.onPackageTap != null
                                  ? () => widget.onPackageTap!(pkg)
                                  : null,
                            ),
                          ),
                        )
                        .toList(growable: false),
                  )
          else if (bills.isEmpty)
            EmptyState(
              icon: Icons.receipt_long_outlined,
              title: _emptyBillsTitle(s, tab),
              message: s.noMatchingBillsMessage,
            )
          else
            Column(
              children: <Widget>[
                ...bills.map(
                  (bill) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: _BillCard(
                      item: bill,
                      onTap: widget.onBillTap != null
                          ? () => widget.onBillTap!(bill)
                          : null,
                    ),
                  ),
                ),
                if (hasMore &&
                    (widget.onLoadMoreForTab != null ||
                        widget.onLoadMore != null))
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s8),
                    child: AppButton(
                      label: isLoadingMore ? s.loading : s.loadMore,
                      variant: AppButtonVariant.secondary,
                      isFullWidth: true,
                      onPressed: isLoadingMore
                          ? null
                          : () {
                              if (widget.onLoadMoreForTab != null) {
                                widget.onLoadMoreForTab!(tab);
                              } else {
                                widget.onLoadMore?.call();
                              }
                            },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  String _listLabel(AppStrings s, BillingTab tab) {
    return switch (tab) {
      BillingTab.today => s.todaysBills,
      BillingTab.dues => s.unpaidPartPaidBills,
      BillingTab.drafts => s.draftBills,
      BillingTab.all => s.allBills,
      BillingTab.packages => s.activePackages,
    };
  }

  String _emptyBillsTitle(AppStrings s, BillingTab tab) {
    return switch (tab) {
      BillingTab.today => s.noBillsToday,
      BillingTab.dues => s.noDueBills,
      BillingTab.drafts => s.noDraftBills,
      BillingTab.all => s.noBillsYet,
      BillingTab.packages => s.noActivePackages,
    };
  }
}

class _BillingKpiCard extends StatelessWidget {
  const _BillingKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tone,
    this.meta = '',
    this.emphasizeValue = false,
    this.isPlaceholder = false,
  });

  final String label;
  final String value;
  final String meta;
  final IconData icon;
  final StatusTone tone;
  final bool emphasizeValue;
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      dense: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.55,
                  ),
                ),
              ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: toneColors.fill,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 13.5, color: toneColors.text),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (isPlaceholder)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 2),
              child: SkeletonBox(width: 82, height: 18),
            )
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: AppTextStyles.tabular(
                  (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: emphasizeValue ? toneColors.text : colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (meta.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: emphasizeValue ? toneColors.text : colors.textSubtle,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({required this.item, this.onTap});

  final BillingBillItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final toneColors = colors.status(item.statusTone);
    final metaParts = <String>[
      item.billNumber,
      if (item.dateText.isNotEmpty) item.dateText,
    ].join(' · ');

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: item.statusTone == StatusTone.neutral
                  ? colors.border
                  : toneColors.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s12 + 3,
              AppSpacing.s12,
              AppSpacing.s12,
              AppSpacing.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppAvatar(name: item.patientName, size: AppAvatarSize.sm),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.patientName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.titleSmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            metaParts,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
                      item.totalText,
                      style: AppTextStyles.tabular(
                        (textTheme.labelLarge ?? const TextStyle()).copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        StatusBadge(
                          label: item.statusLabel,
                          tone: item.statusTone,
                        ),
                        if (item.patientCode.isNotEmpty)
                          Text(
                            item.patientCode,
                            style: AppTextStyles.tabular(
                              (textTheme.labelSmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textSubtle,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    if (item.hasDue && item.dueText.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.danger.fill,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusBadge,
                          ),
                        ),
                        child: Text(
                          AppStrings.of(context).dueWithAmount(item.dueText),
                          style: AppTextStyles.tabular(
                            (textTheme.labelSmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.danger.text,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.textSubtle,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.item, this.onTap});

  final BillingPackageItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final progress = item.progress?.clamp(0.0, 1.0);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(color: colors.brandPrimary),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s12 + 3,
              AppSpacing.s12,
              AppSpacing.s12,
              AppSpacing.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppAvatar(name: item.patientName, size: AppAvatarSize.sm),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.packageName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.titleSmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            <String>[
                              item.patientName,
                              if (item.patientCode.isNotEmpty) item.patientCode,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.tabular(
                              (textTheme.labelSmall ?? const TextStyle())
                                  .copyWith(color: colors.textSubtle),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          item.leftText,
                          style: AppTextStyles.tabular(
                            (textTheme.labelLarge ?? const TextStyle())
                                .copyWith(
                                  color: colors.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        Text(
                          AppStrings.of(context).leftSuffix,
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .copyWith(color: colors.textSubtle),
                        ),
                      ],
                    ),
                  ],
                ),
                if (progress != null) ...<Widget>[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: colors.hoverSecondary,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.brandPrimary,
                      ),
                    ),
                  ),
                ],
                if (item.validTillText.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.event_available_outlined,
                        size: 13,
                        color: colors.textSubtle,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          AppStrings.of(context).validTill(item.validTillText),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabular(
                            (textTheme.labelSmall ?? const TextStyle())
                                .copyWith(color: colors.textSecondary),
                          ),
                        ),
                      ),
                    ],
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
