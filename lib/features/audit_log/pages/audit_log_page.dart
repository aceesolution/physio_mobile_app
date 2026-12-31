import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/audit_log_view_models.dart';

export '../data/audit_log_view_models.dart';

/// Pure presentation Audit Log screen under More -> Clinic.
///
/// Zero static/mocked events and zero API calls — all filter options, events,
/// and callbacks are supplied by the caller.
class AuditLogPage extends StatefulWidget {
  const AuditLogPage({
    this.title = 'Audit log',
    this.totalCount,
    this.subtitle,
    this.actionOptions = const <AppDropdownOption<String>>[],
    this.selectedActionId,
    this.onActionChanged,
    this.areaOptions = const <AppDropdownOption<String>>[],
    this.selectedAreaId,
    this.onAreaChanged,
    this.userOptions = const <AppDropdownOption<String>>[],
    this.selectedUserId,
    this.onUserChanged,
    this.fromDateText,
    this.toDateText,
    this.calendarSystemText,
    this.onFromDateTap,
    this.onToDateTap,
    this.onFromDateClear,
    this.onToDateClear,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearFilters,
    this.searchController,
    this.optionsErrorMessage,
    this.onRetryOptions,
    this.events = const <AuditLogEventItem>[],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.initiallyExpandedIds = const <String>{},
    super.key,
  });

  final String title;
  final int? totalCount;
  final String? subtitle;
  final List<AppDropdownOption<String>> actionOptions;
  final String? selectedActionId;
  final ValueChanged<String?>? onActionChanged;
  final List<AppDropdownOption<String>> areaOptions;
  final String? selectedAreaId;
  final ValueChanged<String?>? onAreaChanged;
  final List<AppDropdownOption<String>> userOptions;
  final String? selectedUserId;
  final ValueChanged<String?>? onUserChanged;
  final String? fromDateText;
  final String? toDateText;
  final String? calendarSystemText;
  final VoidCallback? onFromDateTap;
  final VoidCallback? onToDateTap;
  final VoidCallback? onFromDateClear;
  final VoidCallback? onToDateClear;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearFilters;
  final TextEditingController? searchController;
  final String? optionsErrorMessage;
  final VoidCallback? onRetryOptions;
  final List<AuditLogEventItem> events;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final Set<String> initiallyExpandedIds;

  @override
  State<AuditLogPage> createState() => _AuditLogPageState();
}

class _AuditLogPageState extends State<AuditLogPage> {
  TextEditingController? _ownedSearchController;
  late final Set<String> _expandedIds;

  TextEditingController get _searchController =>
      widget.searchController ?? _ownedSearchController!;

  @override
  void initState() {
    super.initState();
    if (widget.searchController == null) {
      _ownedSearchController = TextEditingController();
    }
    _expandedIds = Set<String>.of(widget.initiallyExpandedIds);
  }

  @override
  void didUpdateWidget(covariant AuditLogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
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
    _ownedSearchController?.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  void _toggleExpanded(String id) {
    setState(() {
      if (!_expandedIds.remove(id)) {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);

    final resolvedSubtitle = widget.subtitle ??
        (widget.totalCount != null
            ? s.auditLogCountSubtitle(widget.totalCount!)
            : s.auditLogSubtitleFallback);

    final validAction =
        widget.selectedActionId != null &&
            widget.actionOptions.any((o) => o.value == widget.selectedActionId)
        ? widget.selectedActionId
        : null;
    final validArea =
        widget.selectedAreaId != null &&
            widget.areaOptions.any((o) => o.value == widget.selectedAreaId)
        ? widget.selectedAreaId
        : null;
    final validUser =
        widget.selectedUserId != null &&
            widget.userOptions.any((o) => o.value == widget.selectedUserId)
        ? widget.selectedUserId
        : null;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: widget.title == 'Audit log' ? s.auditLogTitle : widget.title,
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
            Text(
              resolvedSubtitle,
              style: AppTextStyles.tabular(
                (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const AppGap.s12(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppSearchField(
                    controller: _searchController,
                    hintText: s.auditSearchHint,
                    clearTooltip: s.clearSearch,
                    onChanged: widget.onSearchChanged,
                    onSubmitted: widget.onSearchSubmitted,
                  ),
                  const AppGap.s12(),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1);
                      final stack =
                          constraints.maxWidth < 300 || textScale > 1.2;
                      final actionField = AppDropdownField<String>(
                        hintText: s.allActions,
                        enabled:
                            widget.actionOptions.isNotEmpty &&
                            widget.onActionChanged != null,
                        value: validAction,
                        options: widget.actionOptions,
                        onChanged: widget.onActionChanged,
                      );
                      final areaField = AppDropdownField<String>(
                        hintText: s.allAreas,
                        enabled:
                            widget.areaOptions.isNotEmpty &&
                            widget.onAreaChanged != null,
                        value: validArea,
                        options: widget.areaOptions,
                        onChanged: widget.onAreaChanged,
                      );
                      final userField = AppDropdownField<String>(
                        hintText: s.everyone,
                        enabled:
                            widget.userOptions.isNotEmpty &&
                            widget.onUserChanged != null,
                        value: validUser,
                        options: widget.userOptions,
                        onChanged: widget.onUserChanged,
                      );

                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            actionField,
                            const AppGap.s8(),
                            areaField,
                            const AppGap.s8(),
                            userField,
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(child: actionField),
                              const SizedBox(width: AppSpacing.s8),
                              Expanded(child: areaField),
                            ],
                          ),
                          const AppGap.s8(),
                          userField,
                        ],
                      );
                    },
                  ),
                  const AppGap.s12(),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(context).scale(1);
                      final hasClearableDate =
                          (widget.fromDateText != null &&
                              widget.fromDateText!.isNotEmpty &&
                              widget.onFromDateClear != null) ||
                          (widget.toDateText != null &&
                              widget.toDateText!.isNotEmpty &&
                              widget.onToDateClear != null);
                      final stack =
                          constraints.maxWidth < (hasClearableDate ? 380 : 290) ||
                          textScale > 1.2;
                      final fromField = AppDateFieldShell(
                        label: s.from,
                        valueText: widget.fromDateText,
                        secondaryText: widget.calendarSystemText,
                        hintText: s.selectDate,
                        leadingIcon: Icons.calendar_today_outlined,
                        clearTooltip: s.clearFromDate,
                        onClear: widget.onFromDateClear,
                        enabled: widget.onFromDateTap != null,
                        onTap: widget.onFromDateTap ?? () {},
                      );
                      final toField = AppDateFieldShell(
                        label: s.to,
                        valueText: widget.toDateText,
                        secondaryText: widget.calendarSystemText,
                        hintText: s.selectDate,
                        leadingIcon: Icons.calendar_today_outlined,
                        clearTooltip: s.clearToDate,
                        onClear: widget.onToDateClear,
                        enabled: widget.onToDateTap != null,
                        onTap: widget.onToDateTap ?? () {},
                      );

                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            fromField,
                            const AppGap.s8(),
                            toField,
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          Expanded(child: fromField),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(child: toField),
                        ],
                      );
                    },
                  ),
                  if (widget.optionsErrorMessage != null) ...<Widget>[
                    const AppGap.s8(),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: colors.warning.text,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.optionsErrorMessage!,
                            style: (textTheme.labelSmall ?? const TextStyle())
                                .copyWith(color: colors.textSecondary),
                          ),
                        ),
                        if (widget.onRetryOptions != null) ...<Widget>[
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: widget.onRetryOptions,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Text(
                                s.retry,
                                style:
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.brandPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  if (widget.onClearFilters != null) ...<Widget>[
                    const AppGap.s8(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: widget.onClearFilters,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.filter_alt_off_outlined,
                                size: 14,
                                color: colors.brandPrimary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                s.clearFilters,
                                style: (textTheme.labelSmall ??
                                        const TextStyle())
                                    .copyWith(
                                      color: colors.brandPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const AppGap.s20(),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: colors.info.fill,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.history_rounded,
                      size: 15,
                      color: colors.info.text,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      s.activityEvents,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.labelMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                    ),
                  ),
                  if (widget.events.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      '${widget.events.length}',
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color: colors.textSubtle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (widget.isLoading)
              const Column(
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 92),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 92),
                ],
              )
            else if (widget.errorMessage != null)
              ErrorView(
                title: s.couldNotLoadAuditLog,
                message: widget.errorMessage!,
                retryLabel: s.retry,
                onRetry: widget.onRetry,
              )
            else if (widget.events.isEmpty)
              EmptyState(
                icon: Icons.history_rounded,
                title: widget.onClearFilters != null
                    ? s.noMatchingEvents
                    : s.noAuditEventsYet,
                message: widget.onClearFilters != null
                    ? s.noMatchingEventsMessage
                    : s.noAuditEventsMessage,
              )
            else ...<Widget>[
              ...widget.events.map((event) {
                final isExpanded = _expandedIds.contains(event.id);
                final toneColors = colors.status(event.actionTone);
                final timeStamp = <String>[
                  if (event.dateText.isNotEmpty) event.dateText,
                  if (event.timeText.isNotEmpty) event.timeText,
                ].join(' · ');

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          width: 3,
                          child: ColoredBox(
                            color: event.actionTone == StatusTone.neutral
                                ? colors.border
                                : toneColors.text,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.cardPadding + 3,
                            AppSpacing.s12,
                            AppSpacing.cardPadding,
                            AppSpacing.s12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppSpacing.s8,
                                runSpacing: AppSpacing.s4,
                                children: <Widget>[
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      StatusBadge(
                                        label: event.actionLabel,
                                        tone: event.actionTone,
                                      ),
                                      if (event.areaLabel.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.canvas,
                                            borderRadius: BorderRadius.circular(
                                              AppSpacing.radiusBadge,
                                            ),
                                            border: Border.all(
                                              color: colors.border,
                                            ),
                                          ),
                                          child: Text(
                                            event.areaLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: (textTheme.labelSmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSecondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (timeStamp.isNotEmpty)
                                    Text(
                                      timeStamp,
                                      style: AppTextStyles.tabular(
                                        (textTheme.labelSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textSubtle,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                              const AppGap.s8(),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          event.recordLabel,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: (textTheme.titleSmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        if (event
                                            .actorName
                                            .isNotEmpty) ...<Widget>[
                                          const SizedBox(height: 2),
                                          Text(
                                            '${s.byPrefix} ${event.actorName}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: (textTheme.bodySmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (event.details.isNotEmpty) ...<Widget>[
                                    const SizedBox(width: AppSpacing.s8),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () => _toggleExpanded(event.id),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Text(
                                              s.details,
                                              style: (textTheme.labelSmall ??
                                                      const TextStyle())
                                                  .copyWith(
                                                    color: colors.brandPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              isExpanded
                                                  ? Icons
                                                        .keyboard_arrow_up_rounded
                                                  : Icons
                                                        .keyboard_arrow_down_rounded,
                                              size: 16,
                                              color: colors.brandPrimary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (isExpanded &&
                                  event.details.isNotEmpty) ...<Widget>[
                                const AppGap.s12(),
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.s12),
                                  decoration: BoxDecoration(
                                    color: colors.canvas,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusControl,
                                    ),
                                    border: Border.all(color: colors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: List<Widget>.generate(
                                      event.details.length,
                                      (detailIndex) {
                                        final detail =
                                            event.details[detailIndex];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom:
                                                detailIndex <
                                                    event.details.length - 1
                                                ? 8
                                                : 0,
                                          ),
                                          child: LayoutBuilder(
                                            builder: (context, constraints) {
                                              final textScale =
                                                  MediaQuery.textScalerOf(
                                                    context,
                                                  ).scale(1);
                                              if (constraints.maxWidth < 260 ||
                                                  textScale > 1.2) {
                                                return Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    Text(
                                                      detail.label,
                                                      style:
                                                          (textTheme.labelSmall ??
                                                                  const TextStyle())
                                                              .copyWith(
                                                                color: colors
                                                                    .textSubtle,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      detail.value,
                                                      style: AppTextStyles.tabular(
                                                        (textTheme.bodySmall ??
                                                                const TextStyle())
                                                            .copyWith(
                                                              color: colors
                                                                  .textPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }
                                              return Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  SizedBox(
                                                    width: 84,
                                                    child: Text(
                                                      detail.label,
                                                      style:
                                                          (textTheme.labelSmall ??
                                                                  const TextStyle())
                                                              .copyWith(
                                                                color: colors
                                                                    .textSubtle,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                              ),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: AppSpacing.s8,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      detail.value,
                                                      style: AppTextStyles.tabular(
                                                        (textTheme.bodySmall ??
                                                                const TextStyle())
                                                            .copyWith(
                                                              color: colors
                                                                  .textPrimary,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              if (widget.hasMore && widget.onLoadMore != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s4),
                  child: AppButton(
                    label: widget.isLoadingMore ? s.loading : s.loadMore,
                    variant: AppButtonVariant.secondary,
                    isFullWidth: true,
                    onPressed: widget.isLoadingMore ? null : widget.onLoadMore,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
