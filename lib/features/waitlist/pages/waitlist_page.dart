import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patients_api_service.dart';
import '../data/waitlist_api_service.dart';
import '../data/waitlist_model.dart';
import '../widgets/add_waitlist_sheet.dart';
import '../widgets/waitlist_entry_card.dart';

class WaitlistPage extends StatefulWidget {
  const WaitlistPage({
    this.apiService,
    this.patientsApiService,
    this.initialLoadFuture,
    super.key,
  });

  final WaitlistApiService? apiService;
  final PatientsApiService? patientsApiService;
  final Future<WaitlistResponseModel>? initialLoadFuture;

  @override
  State<WaitlistPage> createState() => _WaitlistPageState();
}

class _WaitlistPageState extends State<WaitlistPage> {
  late final WaitlistApiService _api;
  List<WaitlistEntryModel> _entries = <WaitlistEntryModel>[];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? WaitlistApiService();
    _loadWaitlist(prefetched: widget.initialLoadFuture);
  }

  Future<void> _loadWaitlist({
    bool showLoader = true,
    Future<WaitlistResponseModel>? prefetched,
  }) async {
    final requestId = ++_requestId;

    if (mounted) {
      setState(() {
        if (showLoader && _entries.isEmpty) {
          _isLoading = true;
          _isRefreshing = false;
        } else {
          _isRefreshing = true;
        }
        _errorMessage = null;
      });
    }

    try {
      final response = await (prefetched ?? _api.fetchWaitlist());
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _entries = List<WaitlistEntryModel>.of(response.entries);
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = 'Unable to load waitlist. Please try again.';
      });
    }
  }

  Future<void> _openAddSheet() async {
    final created = await AddWaitlistSheet.show(
      context,
      waitlistApiService: _api,
      patientsApiService: widget.patientsApiService,
    );
    if (!mounted || created == null) return;
    setState(() => _entries.insert(0, created));
    final label = created.name.isNotEmpty ? created.name : 'patient';
    AppSnackbar.success(context, message: 'Added "$label" to waitlist.');
    // Refresh quietly so server-computed openings and metadata are up to date.
    _loadWaitlist(showLoader: false);
  }

  Future<void> _confirmDeleteEntry(
    BuildContext sheetContext,
    WaitlistEntryModel entry,
  ) async {
    final displayName = entry.name.isNotEmpty ? entry.name : 'this entry';
    final confirmed = await AppConfirmDialog.show(
      sheetContext,
      title: 'Remove from waitlist',
      message:
          'Are you sure you want to remove "$displayName" from the waitlist?',
      confirmLabel: 'Remove',
      cancelLabel: 'Cancel',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      await _api.deleteWaitlist(entry.id);
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      setState(() => _entries.removeWhere((e) => e.id == entry.id));
      AppSnackbar.info(
        context,
        message: 'Removed "$displayName" from waitlist.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      AppSnackbar.error(
        context,
        message: 'Unable to remove from waitlist. Please try again.',
      );
    }
  }

  Future<void> _showEntryDetail(WaitlistEntryModel entry) {
    return AppBottomSheet.show<void>(
      context,
      title: entry.name.isNotEmpty ? entry.name : 'Waitlist entry',
      showCloseButton: true,
      closeTooltip: 'Close',
      builder: (sheetContext) {
        final colors = sheetContext.appColors;
        final textTheme = Theme.of(sheetContext).textTheme;
        final successTone = colors.status(StatusTone.success);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: entry.statusLabel,
                tone: entry.statusTone,
              ),
            ),
            const AppGap.s12(),
            KeyValueList(
              items: <KeyValueItem>[
                if (entry.code.isNotEmpty)
                  KeyValueItem(label: 'Patient ID', value: entry.code),
                if (entry.phone.isNotEmpty)
                  KeyValueItem(
                    label: 'Phone',
                    value: entry.phone,
                    enableCopy: true,
                    copiedMessage: 'Phone copied.',
                  ),
                if (entry.branchName.isNotEmpty)
                  KeyValueItem(label: 'Branch', value: entry.branchName),
                if (entry.physioName.isNotEmpty)
                  KeyValueItem(
                    label: 'Physiotherapist',
                    value: entry.physioName,
                  ),
                if (entry.displayKind.isNotEmpty)
                  KeyValueItem(label: 'Visit type', value: entry.displayKind),
                if (entry.displayWhen.isNotEmpty)
                  KeyValueItem(label: 'Time of day', value: entry.displayWhen),
                if (entry.dateRangeLabel.isNotEmpty)
                  KeyValueItem(
                    label: 'Date window',
                    value: entry.dateRangeLabel,
                  ),
                if (entry.addedBs.isNotEmpty)
                  KeyValueItem(label: 'Added', value: '${entry.addedBs} BS'),
              ],
            ),
            if (entry.note.isNotEmpty) ...<Widget>[
              const AppGap.s16(),
              Text(
                'NOTE',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const AppGap.s8(),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  entry.note,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            if (entry.openings.isNotEmpty) ...<Widget>[
              const AppGap.s20(),
              Text(
                'OPENING SLOTS (${entry.openings.length})',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const AppGap.s8(),
              ...List<Widget>.generate(entry.openings.length, (index) {
                final opening = entry.openings[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < entry.openings.length - 1
                        ? AppSpacing.s8
                        : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: successTone.fill,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: successTone.text,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                <String>[
                                  if (opening.time.isNotEmpty) opening.time,
                                  if (opening.dateBs.isNotEmpty)
                                    '${opening.dateBs} BS',
                                ].join(' · '),
                                style: AppTextStyles.tabular(
                                  (textTheme.titleSmall ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              if (opening.physioName.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  opening.physioName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      (textTheme.bodySmall ?? const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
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
            ],
            if (entry.id.isNotEmpty) ...<Widget>[
              const AppGap.s16(),
              AppButton(
                label: 'Remove from waitlist',
                leadingIcon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.dangerOutline,
                isFullWidth: true,
                onPressed: () => _confirmDeleteEntry(sheetContext, entry),
              ),
            ],
            const AppGap.s16(),
          ],
        );
      },
    );
  }

  Widget _buildBodyContent(BuildContext context) {
    if (_isLoading) {
      return Column(
        key: const ValueKey<String>('loading'),
        children: List<Widget>.generate(
          4,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index < 3 ? AppSpacing.s12 : 0),
            child: const SkeletonBox(width: double.infinity, height: 104),
          ),
        ),
      );
    }

    if (_errorMessage != null && _entries.isEmpty) {
      return ErrorView(
        key: const ValueKey<String>('error'),
        title: 'Could not load waitlist',
        message: _errorMessage!,
        retryLabel: 'Retry',
        onRetry: _loadWaitlist,
      );
    }

    if (_entries.isEmpty) {
      return const Padding(
        key: ValueKey<String>('empty'),
        padding: EdgeInsets.only(top: AppSpacing.s32),
        child: EmptyState(
          icon: Icons.schedule_outlined,
          title: 'Nobody is waiting.',
          message:
              'Patients who want an earlier or particular time appear here so you can book or email an offer.',
        ),
      );
    }

    return Column(
      key: ValueKey<String>('list-${_entries.length}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(_entries.length, (index) {
        final entry = _entries[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < _entries.length - 1 ? AppSpacing.s12 : 0,
          ),
          child: WaitlistEntryCard(
            entry: entry,
            onTap: () => _showEntryDetail(entry),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      usePagePadding: false,
      appBar: const AppAppBar(title: 'Waitlist'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        backgroundColor: colors.brandPrimary,
        foregroundColor: colors.onBrand,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(
          'Add to waitlist',
          style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
            color: colors.onBrand,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_isRefreshing)
            LinearProgressIndicator(
              minHeight: 2,
              color: colors.brandPrimary,
              backgroundColor: colors.border,
            ),
          Expanded(
            child: RefreshIndicator(
              color: colors.brandPrimary,
              backgroundColor: colors.surface,
              onRefresh: () => _loadWaitlist(showLoader: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.s16,
                  AppSpacing.pageMargin,
                  88,
                ),
                children: <Widget>[
                  if (!_isLoading &&
                      _errorMessage == null &&
                      _entries.isNotEmpty) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 2,
                        bottom: AppSpacing.s12,
                      ),
                      child: Text(
                        _entries.length == 1
                            ? '1 PATIENT WAITING'
                            : '${_entries.length} PATIENTS WAITING',
                        style: AppTextStyles.tabular(
                          (textTheme.labelSmall ?? const TextStyle()).copyWith(
                            color: colors.textSubtle,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 120),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _buildBodyContent(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
