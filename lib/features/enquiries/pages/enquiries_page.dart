import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/enquiries_api_service.dart';
import '../data/enquiry_model.dart';
import '../widgets/enquiry_list_card.dart';

enum EnquiryStatusFilter {
  newOnly('new'),
  contacted('contacted'),
  closed('closed'),
  all('');

  const EnquiryStatusFilter(this.apiValue);
  final String apiValue;
}

class EnquiriesPage extends StatefulWidget {
  const EnquiriesPage({
    this.apiService,
    this.initialLoadFuture,
    this.onRefresh,
    super.key,
  });

  final EnquiriesApiService? apiService;
  final Future<EnquiriesResponseModel>? initialLoadFuture;
  final Future<void> Function()? onRefresh;

  @override
  State<EnquiriesPage> createState() => _EnquiriesPageState();
}

class _EnquiriesPageState extends State<EnquiriesPage> {
  late final EnquiriesApiService _api;
  EnquiryStatusFilter _selectedFilter = EnquiryStatusFilter.newOnly;
  final Map<EnquiryStatusFilter, List<EnquiryModel>> _cache =
      <EnquiryStatusFilter, List<EnquiryModel>>{};
  List<EnquiryModel> _enquiries = <EnquiryModel>[];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  int _newCount = 0;
  int _contactedCount = 0;
  int _closedCount = 0;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? EnquiriesApiService();
    _loadEnquiries(prefetched: widget.initialLoadFuture, refreshCounts: true);
  }

  Future<void> _loadAllCounts(int requestId) async {
    final otherFilters = <EnquiryStatusFilter>[
      EnquiryStatusFilter.newOnly,
      EnquiryStatusFilter.contacted,
      EnquiryStatusFilter.closed,
    ].where((f) => f != _selectedFilter);

    final results = await Future.wait<EnquiriesResponseModel?>(
      otherFilters.map((filter) async {
        try {
          return await _api.fetchEnquiries(status: filter.apiValue);
        } catch (_) {
          return null;
        }
      }),
    );

    if (!mounted || requestId != _requestId) return;

    var i = 0;
    setState(() {
      for (final filter in otherFilters) {
        final response = results[i++];
        if (response == null) continue;
        _cache[filter] = List<EnquiryModel>.of(response.results);
        switch (filter) {
          case EnquiryStatusFilter.newOnly:
            _newCount = response.count;
          case EnquiryStatusFilter.contacted:
            _contactedCount = response.count;
          case EnquiryStatusFilter.closed:
            _closedCount = response.count;
          case EnquiryStatusFilter.all:
            break;
        }
      }
    });
  }

  Future<void> _loadEnquiries({
    bool showLoader = true,
    bool refreshCounts = false,
    Future<EnquiriesResponseModel>? prefetched,
  }) async {
    final requestId = ++_requestId;
    final filter = _selectedFilter;
    final cached = _cache[filter];

    if (mounted) {
      setState(() {
        if (cached != null) {
          _enquiries = cached;
          _isLoading = false;
          _isRefreshing = true;
        } else if (showLoader) {
          _isLoading = true;
          _isRefreshing = false;
        } else {
          _isRefreshing = true;
        }
        _errorMessage = null;
      });
    }

    final countsFuture = refreshCounts ? _loadAllCounts(requestId) : null;

    try {
      final response =
          await (prefetched ?? _api.fetchEnquiries(status: filter.apiValue));
      if (!mounted || requestId != _requestId) return;

      final items = List<EnquiryModel>.of(response.results);
      setState(() {
        _cache[filter] = items;
        _enquiries = items;
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = null;
        switch (filter) {
          case EnquiryStatusFilter.newOnly:
            _newCount = response.count;
          case EnquiryStatusFilter.contacted:
            _contactedCount = response.count;
          case EnquiryStatusFilter.closed:
            _closedCount = response.count;
          case EnquiryStatusFilter.all:
            if (!refreshCounts) {
              _newCount = items
                  .where((e) => e.status.toLowerCase() == 'new')
                  .length;
              _contactedCount = items
                  .where((e) => e.status.toLowerCase() == 'contacted')
                  .length;
              _closedCount = items
                  .where((e) => e.status.toLowerCase() == 'closed')
                  .length;
            }
        }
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
        _errorMessage = 'Unable to load enquiries. Please try again.';
      });
    }

    if (countsFuture != null) {
      await countsFuture;
    }
  }

  Future<void> _handleRefresh({bool showLoader = false}) async {
    await Future.wait<void>(<Future<void>>[
      _loadEnquiries(showLoader: showLoader, refreshCounts: true),
      if (widget.onRefresh != null) widget.onRefresh!(),
    ]);
  }

  void _selectFilter(EnquiryStatusFilter value) {
    if (_selectedFilter == value) return;
    setState(() => _selectedFilter = value);
    _loadEnquiries();
  }

  void _applyStatusUpdate(EnquiryModel previous, EnquiryModel updated) {
    final oldKey = previous.status.trim().toLowerCase();
    final newKey = updated.status.trim().toLowerCase();

    EnquiryStatusFilter? filterForStatus(String key) => switch (key) {
      'new' => EnquiryStatusFilter.newOnly,
      'contacted' => EnquiryStatusFilter.contacted,
      'closed' => EnquiryStatusFilter.closed,
      _ => null,
    };

    void adjustCount(String key, int delta) {
      switch (key) {
        case 'new':
          _newCount = (_newCount + delta).clamp(0, 1 << 30);
        case 'contacted':
          _contactedCount = (_contactedCount + delta).clamp(0, 1 << 30);
        case 'closed':
          _closedCount = (_closedCount + delta).clamp(0, 1 << 30);
      }
    }

    setState(() {
      if (oldKey != newKey) {
        adjustCount(oldKey, -1);
        adjustCount(newKey, 1);
      }

      final oldFilter = filterForStatus(oldKey);
      if (oldFilter != null && oldFilter != filterForStatus(newKey)) {
        _cache[oldFilter]?.removeWhere((e) => e.id == updated.id);
      }

      final newFilter = filterForStatus(newKey);
      if (newFilter != null && _cache.containsKey(newFilter)) {
        final targetList = _cache[newFilter]!;
        final existingIdx = targetList.indexWhere((e) => e.id == updated.id);
        if (existingIdx != -1) {
          targetList[existingIdx] = updated;
        } else {
          targetList.insert(0, updated);
        }
      }

      final allList = _cache[EnquiryStatusFilter.all];
      if (allList != null) {
        final allIdx = allList.indexWhere((e) => e.id == updated.id);
        if (allIdx != -1) {
          allList[allIdx] = updated;
        }
      }

      if (_selectedFilter == EnquiryStatusFilter.all) {
        final idx = _enquiries.indexWhere((e) => e.id == updated.id);
        if (idx != -1) _enquiries[idx] = updated;
      } else if (_selectedFilter.apiValue == newKey) {
        final idx = _enquiries.indexWhere((e) => e.id == updated.id);
        if (idx != -1) {
          _enquiries[idx] = updated;
        } else {
          _enquiries.insert(0, updated);
        }
      } else {
        _enquiries.removeWhere((e) => e.id == updated.id);
      }
    });
  }

  Future<void> _showEnquiryDetail(EnquiryModel item) async {
    final updated = await AppBottomSheet.show<EnquiryModel>(
      context,
      title: item.name.isNotEmpty ? item.name : 'Enquiry details',
      showCloseButton: true,
      closeTooltip: 'Close',
      builder: (_) => _EnquiryDetailSheet(item: item, api: _api),
    );
    if (!mounted || updated == null) return;
    _applyStatusUpdate(item, updated);
    AppSnackbar.success(
      context,
      message: 'Status updated to ${updated.statusLabel}.',
    );
  }

  String get _emptyTitle => switch (_selectedFilter) {
    EnquiryStatusFilter.newOnly => 'No new enquiries',
    EnquiryStatusFilter.contacted => 'No contacted enquiries',
    EnquiryStatusFilter.closed => 'No closed enquiries',
    EnquiryStatusFilter.all => 'No enquiries yet',
  };

  String get _emptyMessage => switch (_selectedFilter) {
    EnquiryStatusFilter.newOnly =>
      'Appointment requests sent from your website appear here.',
    EnquiryStatusFilter.contacted =>
      'Enquiries you have followed up with appear here.',
    EnquiryStatusFilter.closed =>
      'Resolved or dismissed requests are kept here for reference.',
    EnquiryStatusFilter.all =>
      "Messages sent from your website's contact form arrive here.",
  };

  Widget _buildBodyContent(BuildContext context) {
    if (_isLoading) {
      return Column(
        key: const ValueKey<String>('loading'),
        children: List<Widget>.generate(
          4,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index < 3 ? AppSpacing.s12 : 0),
            child: const SkeletonBox(width: double.infinity, height: 92),
          ),
        ),
      );
    }

    if (_errorMessage != null && _enquiries.isEmpty) {
      return ErrorView(
        key: const ValueKey<String>('error'),
        title: 'Could not load enquiries',
        message: _errorMessage!,
        retryLabel: 'Retry',
        onRetry: () => _loadEnquiries(refreshCounts: true),
      );
    }

    if (_enquiries.isEmpty) {
      return Padding(
        key: ValueKey<String>('empty-${_selectedFilter.name}'),
        padding: const EdgeInsets.only(top: AppSpacing.s32),
        child: EmptyState(
          icon: Icons.inbox_outlined,
          title: _emptyTitle,
          message: _emptyMessage,
        ),
      );
    }

    return Column(
      key: ValueKey<String>(
        'list-${_selectedFilter.name}-${_enquiries.length}',
      ),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(_enquiries.length, (index) {
        final item = _enquiries[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < _enquiries.length - 1 ? AppSpacing.s12 : 0,
          ),
          child: EnquiryListCard(
            item: item,
            onTap: () => _showEnquiryDetail(item),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      appBar: const AppAppBar(title: 'Enquiries'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_isRefreshing)
            LinearProgressIndicator(
              minHeight: 2,
              color: colors.brandPrimary,
              backgroundColor: colors.border,
            ),
          Container(
            color: colors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.s8,
              AppSpacing.pageMargin,
              AppSpacing.s12,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  _FilterCountPill(
                    label: 'New',
                    count: _newCount,
                    tone: StatusTone.info,
                    selected: _selectedFilter == EnquiryStatusFilter.newOnly,
                    onTap: () => _selectFilter(EnquiryStatusFilter.newOnly),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  _FilterCountPill(
                    label: 'Contacted',
                    count: _contactedCount,
                    tone: StatusTone.warning,
                    selected: _selectedFilter == EnquiryStatusFilter.contacted,
                    onTap: () => _selectFilter(EnquiryStatusFilter.contacted),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  _FilterCountPill(
                    label: 'Closed',
                    count: _closedCount,
                    tone: StatusTone.neutral,
                    selected: _selectedFilter == EnquiryStatusFilter.closed,
                    onTap: () => _selectFilter(EnquiryStatusFilter.closed),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  _FilterCountPill(
                    label: 'All',
                    tone: StatusTone.neutral,
                    selected: _selectedFilter == EnquiryStatusFilter.all,
                    onTap: () => _selectFilter(EnquiryStatusFilter.all),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: colors.border),
          Expanded(
            child: RefreshIndicator(
              color: colors.brandPrimary,
              backgroundColor: colors.surface,
              onRefresh: () => _handleRefresh(showLoader: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.s16,
                  AppSpacing.pageMargin,
                  AppSpacing.s32,
                ),
                children: <Widget>[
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

class _FilterCountPill extends StatelessWidget {
  const _FilterCountPill({
    required this.label,
    required this.tone,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final int? count;
  final StatusTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? colors.brandPrimary : colors.canvas,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: selected ? colors.brandPrimary : colors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  color: selected ? colors.onBrand : colors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.onBrand.withValues(alpha: 0.2)
                        : toneColors.fill,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '$count',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: selected ? colors.onBrand : toneColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EnquiryDetailSheet extends StatefulWidget {
  const _EnquiryDetailSheet({required this.item, required this.api});

  final EnquiryModel item;
  final EnquiriesApiService api;

  @override
  State<_EnquiryDetailSheet> createState() => _EnquiryDetailSheetState();
}

class _EnquiryDetailSheetState extends State<_EnquiryDetailSheet> {
  late String _selectedStatus;
  bool _isUpdating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final initial = widget.item.status.trim().toLowerCase();
    _selectedStatus = switch (initial) {
      'new' || 'contacted' || 'closed' => initial,
      _ => 'new',
    };
  }

  Future<void> _changeStatus(String nextStatus) async {
    if (_isUpdating || nextStatus == _selectedStatus) return;

    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      final updated = await widget.api.updateEnquiryStatus(
        id: widget.item.id,
        status: nextStatus,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
        _errorMessage = 'Unable to update status. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            StatusBadge(label: item.statusLabel, tone: item.statusTone),
            if (_isUpdating) ...<Widget>[
              const SizedBox(width: AppSpacing.s12),
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.brandPrimary,
                ),
              ),
            ],
          ],
        ),
        if (item.id.isNotEmpty) ...<Widget>[
          const AppGap.s16(),
          Text(
            'UPDATE STATUS',
            style: textTheme.labelSmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const AppGap.s8(),
          AppSegmentedButton<String>(
            enabled: !_isUpdating,
            selectedValue: _selectedStatus,
            onChanged: _changeStatus,
            options: const <AppSegmentOption<String>>[
              AppSegmentOption<String>(value: 'new', label: 'New'),
              AppSegmentOption<String>(value: 'contacted', label: 'Contacted'),
              AppSegmentOption<String>(value: 'closed', label: 'Closed'),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: _errorMessage != null && _errorMessage!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s12),
                    child: AppBanner(
                      title: _errorMessage!,
                      tone: StatusTone.danger,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
        const AppGap.s16(),
        KeyValueList(
          items: <KeyValueItem>[
            if (item.phone.isNotEmpty)
              KeyValueItem(
                label: 'Phone',
                value: item.phone,
                enableCopy: true,
                copiedMessage: 'Phone copied.',
              ),
            if (item.email.isNotEmpty)
              KeyValueItem(
                label: 'Email',
                value: item.email,
                enableCopy: true,
                copiedMessage: 'Email copied.',
              ),
            if (item.preferredDate.isNotEmpty)
              KeyValueItem(label: 'Preferred date', value: item.preferredDate),
            if (item.page.isNotEmpty)
              KeyValueItem(label: 'Source page', value: item.page),
            if (item.createdDateDisplay.isNotEmpty)
              KeyValueItem(label: 'Received', value: item.createdDateDisplay),
          ],
        ),
        if (item.message.isNotEmpty) ...<Widget>[
          const AppGap.s16(),
          Text(
            'MESSAGE',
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
              item.message,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
        ],
        const AppGap.s16(),
      ],
    );
  }
}
