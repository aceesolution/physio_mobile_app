import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/reports_view_models.dart';

enum _ReportViewMode { cards, table }

/// Pure presentation Report detail screen with period picker, Excel/PDF export
/// actions, responsive Cards view (default on mobile), and scrollable Table
/// view matching the desktop layout.
///
/// Zero static/mock rows and zero API calls.
class ReportDetailPage extends StatefulWidget {
  const ReportDetailPage({
    required this.title,
    this.description = '',
    this.periodOptions = const <AppDropdownOption<String>>[],
    this.selectedPeriodId,
    this.onPeriodChanged,
    this.branchOptions = const <AppDropdownOption<String>>[],
    this.selectedBranchId,
    this.onBranchChanged,
    this.physioOptions = const <AppDropdownOption<String>>[],
    this.selectedPhysioId,
    this.onPhysioChanged,
    this.dateRangeText = '',
    this.columns = const <ReportColumnViewModel>[],
    this.rows = const <ReportRowViewModel>[],
    this.totals = const <ReportTotalItem>[],
    this.footnoteText = 'Exports are recorded in the audit log.',
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onExportExcelTap,
    this.onExportPdfTap,
    this.initialTableMode = false,
    super.key,
  });

  final String title;
  final String description;
  final List<AppDropdownOption<String>> periodOptions;
  final String? selectedPeriodId;
  final ValueChanged<String?>? onPeriodChanged;
  final List<AppDropdownOption<String>> branchOptions;
  final String? selectedBranchId;
  final ValueChanged<String?>? onBranchChanged;
  final List<AppDropdownOption<String>> physioOptions;
  final String? selectedPhysioId;
  final ValueChanged<String?>? onPhysioChanged;
  final String dateRangeText;
  final List<ReportColumnViewModel> columns;
  final List<ReportRowViewModel> rows;
  final List<ReportTotalItem> totals;
  final String footnoteText;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onExportExcelTap;
  final VoidCallback? onExportPdfTap;
  final bool initialTableMode;

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  late _ReportViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _viewMode = widget.initialTableMode
        ? _ReportViewMode.table
        : _ReportViewMode.cards;
  }

  Future<void> _handleRefresh() async {
    await widget.onRefresh?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final validPeriod =
        widget.selectedPeriodId != null &&
            widget.periodOptions.any((o) => o.value == widget.selectedPeriodId)
        ? widget.selectedPeriodId
        : null;
    final validBranch =
        widget.selectedBranchId != null &&
            widget.branchOptions.any((o) => o.value == widget.selectedBranchId)
        ? widget.selectedBranchId
        : null;
    final validPhysio =
        widget.selectedPhysioId != null &&
            widget.physioOptions.any((o) => o.value == widget.selectedPhysioId)
        ? widget.selectedPhysioId
        : null;

    final footerParts = <String>[
      if (widget.rows.isNotEmpty)
        '${widget.rows.length} row${widget.rows.length == 1 ? '' : 's'}.',
      if (widget.footnoteText.isNotEmpty)
        widget.footnoteText == 'Exports are recorded in the audit log.'
            ? s.reportExportFootnote
            : widget.footnoteText,
    ];

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: widget.title),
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
            if (widget.description.isNotEmpty) ...<Widget>[
              Text(
                widget.description,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const AppGap.s12(),
            ],
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (widget.periodOptions.isNotEmpty ||
                      widget.onPeriodChanged != null)
                    AppDropdownField<String>(
                      label: s.period,
                      hintText: s.selectPeriod,
                      enabled:
                          widget.periodOptions.isNotEmpty &&
                          widget.onPeriodChanged != null,
                      value: validPeriod,
                      options: widget.periodOptions,
                      onChanged: widget.onPeriodChanged,
                    ),
                  if (widget.branchOptions.isNotEmpty) ...<Widget>[
                    const AppGap.s12(),
                    AppDropdownField<String>(
                      label: s.branch,
                      hintText: s.allBranches,
                      enabled: widget.onBranchChanged != null,
                      value: validBranch,
                      options: widget.branchOptions,
                      onChanged: widget.onBranchChanged,
                    ),
                  ],
                  if (widget.physioOptions.isNotEmpty) ...<Widget>[
                    const AppGap.s12(),
                    AppDropdownField<String>(
                      label: s.physiotherapist,
                      hintText: s.allPhysiotherapists,
                      enabled: widget.onPhysioChanged != null,
                      value: validPhysio,
                      options: widget.physioOptions,
                      onChanged: widget.onPhysioChanged,
                    ),
                  ],
                  if (widget.dateRangeText.isNotEmpty) ...<Widget>[
                    const AppGap.s8(),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.dateRangeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.tabular(
                              (textTheme.labelSmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const AppGap.s12(),
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: <Widget>[
                      AppButton(
                        label: s.excel,
                        leadingIcon: Icons.table_chart_outlined,
                        variant: AppButtonVariant.secondary,
                        size: AppButtonSize.compact,
                        onPressed: widget.onExportExcelTap,
                      ),
                      AppButton(
                        label: s.pdf,
                        leadingIcon: Icons.picture_as_pdf_outlined,
                        variant: AppButtonVariant.secondary,
                        size: AppButtonSize.compact,
                        onPressed: widget.onExportPdfTap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (widget.rows.isNotEmpty && widget.columns.isNotEmpty) ...<Widget>[
              const AppGap.s16(),
              AppSegmentedButton<_ReportViewMode>(
                selectedValue: _viewMode,
                onChanged: (mode) => setState(() => _viewMode = mode),
                options: <AppSegmentOption<_ReportViewMode>>[
                  AppSegmentOption<_ReportViewMode>(
                    value: _ReportViewMode.cards,
                    label: s.cards,
                  ),
                  AppSegmentOption<_ReportViewMode>(
                    value: _ReportViewMode.table,
                    label: s.table,
                  ),
                ],
              ),
            ],
            const AppGap.s16(),
            if (widget.isLoading)
              const Column(
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 96),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 96),
                ],
              )
            else if (widget.errorMessage != null)
              ErrorView(
                title: s.couldNotLoadReport,
                message: widget.errorMessage!,
                retryLabel: s.retry,
                onRetry: widget.onRetry,
              )
            else if (widget.rows.isEmpty)
              EmptyState(
                icon: Icons.bar_chart_rounded,
                title: s.noReportDataYet,
                message: s.noReportDataMessage,
              )
            else if (_viewMode == _ReportViewMode.cards)
              _ReportCardsList(
                columns: widget.columns,
                rows: widget.rows,
              )
            else
              _ReportHorizontalTable(
                columns: widget.columns,
                rows: widget.rows,
              ),
            if (widget.totals.isNotEmpty && !widget.isLoading) ...<Widget>[
              const AppGap.s16(),
              AppCard(
                dense: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      s.total.toUpperCase(),
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textSubtle,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                    ),
                    const AppGap.s8(),
                    ...List<Widget>.generate(widget.totals.length, (index) {
                      final total = widget.totals[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < widget.totals.length - 1 ? 6 : 0,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                total.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: (textTheme.bodySmall ??
                                        const TextStyle())
                                    .copyWith(color: colors.textSecondary),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Flexible(
                              child: Text(
                                total.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.tabular(
                                  (textTheme.titleSmall ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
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
            ],
            if (footerParts.isNotEmpty) ...<Widget>[
              const AppGap.s12(),
              Text(
                footerParts.join(' '),
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportCardsList extends StatelessWidget {
  const _ReportCardsList({
    required this.columns,
    required this.rows,
  });

  final List<ReportColumnViewModel> columns;
  final List<ReportRowViewModel> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows
          .map((row) {
            final heading = row.title.isNotEmpty
                ? row.title
                : (row.values.isNotEmpty ? row.values.first : '');
            final subtitle = row.subtitle;
            final pairCount = columns.length < row.values.length
                ? columns.length
                : row.values.length;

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
                      child: ColoredBox(color: colors.border),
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
                          if (heading.isNotEmpty)
                            Text(
                              heading,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.titleSmall ??
                                      const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          if (subtitle.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.tabular(
                                (textTheme.bodySmall ?? const TextStyle())
                                    .copyWith(color: colors.textSecondary),
                              ),
                            ),
                          ],
                          if (pairCount > 0) ...<Widget>[
                            const AppGap.s8(),
                            const AppDivider(),
                            const AppGap.s8(),
                            Wrap(
                              spacing: AppSpacing.s16,
                              runSpacing: 6,
                              children: List<Widget>.generate(pairCount, (i) {
                                final col = columns[i];
                                final val = row.values[i];
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      '${col.label}: ',
                                      style: (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(color: colors.textSubtle),
                                    ),
                                    Flexible(
                                      child: Text(
                                        val.isNotEmpty ? val : '—',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.tabular(
                                          (textTheme.labelSmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: val.isNotEmpty
                                                    ? colors.textSecondary
                                                    : colors.textSubtle,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }
}

class _ReportHorizontalTable extends StatelessWidget {
  const _ReportHorizontalTable({
    required this.columns,
    required this.rows,
  });

  final List<ReportColumnViewModel> columns;
  final List<ReportRowViewModel> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStatePropertyAll<Color>(colors.canvas),
          columnSpacing: AppSpacing.s20,
          horizontalMargin: AppSpacing.s16,
          columns: columns
              .map(
                (col) => DataColumn(
                  numeric: col.isNumeric,
                  label: Text(
                    col.label.toUpperCase(),
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                      color: colors.textSubtle,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              )
              .toList(growable: false),
          rows: rows
              .map(
                (row) => DataRow(
                  cells: List<DataCell>.generate(columns.length, (i) {
                    final value = i < row.values.length ? row.values[i] : '';
                    return DataCell(
                      Text(
                        value.isNotEmpty ? value : '—',
                        style: AppTextStyles.tabular(
                          (textTheme.bodySmall ?? const TextStyle()).copyWith(
                            color: value.isNotEmpty
                                ? colors.textPrimary
                                : colors.textSubtle,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              )
              .toList(growable: false),
        ),
      ),
    );
  }
}
