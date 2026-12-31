import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/audit_log_api_service.dart';
import '../data/audit_log_model.dart';
import '../pages/audit_log_page.dart';

class AuditLogHost extends StatefulWidget {
  const AuditLogHost({this.apiService, super.key});

  final AuditLogApiService? apiService;

  @override
  State<AuditLogHost> createState() => _AuditLogHostState();
}

class _AuditLogHostState extends State<AuditLogHost> {
  late final AuditLogApiService _apiService;
  final TextEditingController _searchController = TextEditingController();

  AuditEventOptionsModel? _options;
  List<AuditEventModel> _events = const <AuditEventModel>[];
  int? _totalCount;
  int _currentPage = 1;
  bool _hasMore = false;

  String _selectedAction = '';
  String _selectedModule = '';
  String _selectedActor = '';
  DateTime? _fromDate;
  DateTime? _toDate;
  String _searchQuery = '';

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _optionsErrorMessage;
  int _requestToken = 0;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? AuditLogApiService();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _selectedAction.isNotEmpty ||
      _selectedModule.isNotEmpty ||
      _selectedActor.isNotEmpty ||
      _fromDate != null ||
      _toDate != null ||
      _searchQuery.isNotEmpty;

  Future<void> _loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      _loadOptions(),
      _loadEvents(reset: true),
    ]);
  }

  Future<void> _loadOptions() async {
    try {
      final fetched = await _apiService.fetchOptions();
      if (!mounted) return;
      setState(() {
        _options = fetched;
        _optionsErrorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _optionsErrorMessage = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _optionsErrorMessage = 'Filter options could not be loaded.',
      );
    }
  }

  Future<void> _loadEvents({
    required bool reset,
    bool showLoader = true,
  }) async {
    final token = ++_requestToken;
    final nextPage = reset ? 1 : _currentPage + 1;

    if (reset) {
      if (mounted) {
        setState(() {
          if (showLoader) {
            _isLoading = true;
          }
          _isLoadingMore = false;
          _errorMessage = null;
        });
      }
    } else {
      if (_isLoadingMore || !_hasMore) return;
      if (mounted) {
        setState(() => _isLoadingMore = true);
      }
    }

    try {
      final fetched = await _apiService.fetchEvents(
        page: nextPage,
        action: _selectedAction,
        module: _selectedModule,
        actor: _selectedActor,
        from: _fromDate != null ? _formatApiDate(_fromDate!) : null,
        to: _toDate != null ? _formatApiDate(_toDate!) : null,
        q: _searchQuery,
      );
      if (!mounted || token != _requestToken) return;

      setState(() {
        _events = reset
            ? fetched.results
            : <AuditEventModel>[..._events, ...fetched.results];
        _totalCount = fetched.count;
        _currentPage = nextPage;
        _hasMore = fetched.hasNext;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || token != _requestToken) return;
      if (reset) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
          _errorMessage = error.message;
        });
      } else {
        setState(() => _isLoadingMore = false);
        AppSnackbar.error(context, message: error.message);
      }
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      if (reset) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
          _errorMessage = 'Unable to load audit log. Please try again.';
        });
      } else {
        setState(() => _isLoadingMore = false);
        AppSnackbar.error(context, message: 'Unable to load more events.');
      }
    }
  }

  String _formatApiDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final current = isFrom ? _fromDate : _toDate;
    final initial = current ?? (isFrom ? _toDate : _fromDate) ?? now;
    final firstDate = isFrom
        ? DateTime(2020)
        : (_fromDate ?? DateTime(2020));
    final lastDate = isFrom
        ? (_toDate ?? DateTime(now.year + 1, 12, 31))
        : DateTime(now.year + 1, 12, 31);

    final clampedInitial = initial.isBefore(firstDate)
        ? firstDate
        : (initial.isAfter(lastDate) ? lastDate : initial);

    final picked = await showAppBsDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isFrom ? 'From date (BS)' : 'To date (BS)',
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (isFrom) {
        _fromDate = picked;
      } else {
        _toDate = picked;
      }
    });
    await _loadEvents(reset: true);
  }

  void _handleSearchChanged(String value) {
    // Ignore stale debounced callbacks if the search field was cleared or edited.
    final effective = _searchController.text.trim();
    if (value.trim() != effective) return;
    if (effective == _searchQuery) return;
    setState(() => _searchQuery = effective);
    _loadEvents(reset: true);
  }

  void _handleSearchSubmitted(String value) {
    final trimmed = value.trim();
    if (trimmed == _searchQuery) return;
    setState(() => _searchQuery = trimmed);
    _loadEvents(reset: true);
  }

  void _clearDate({required bool isFrom}) {
    setState(() {
      if (isFrom) {
        _fromDate = null;
      } else {
        _toDate = null;
      }
    });
    _loadEvents(reset: true);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedAction = '';
      _selectedModule = '';
      _selectedActor = '';
      _fromDate = null;
      _toDate = null;
      _searchQuery = '';
    });
    _loadEvents(reset: true);
  }

  List<AppDropdownOption<String>> _buildActionOptions() {
    final opts = _options;
    if (opts == null || opts.actions.isEmpty) {
      return const <AppDropdownOption<String>>[];
    }
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'All actions'),
      ...opts.actions.map(
        (action) => AppDropdownOption<String>(
          value: action,
          label: AuditEventModel.actionLabelFor(action),
        ),
      ),
    ];
  }

  List<AppDropdownOption<String>> _buildAreaOptions() {
    final opts = _options;
    if (opts == null || opts.modules.isEmpty) {
      return const <AppDropdownOption<String>>[];
    }
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'All areas'),
      ...opts.modules.map(
        (module) => AppDropdownOption<String>(
          value: module,
          label: AuditEventModel.moduleLabelFor(module),
        ),
      ),
    ];
  }

  List<AppDropdownOption<String>> _buildUserOptions() {
    final opts = _options;
    if (opts == null || opts.actors.isEmpty) {
      return const <AppDropdownOption<String>>[];
    }
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'Everyone'),
      ...opts.actors.map(
        (actor) => AppDropdownOption<String>(
          value: actor.id,
          label: actor.displayLabel,
        ),
      ),
    ];
  }

  AuditLogEventItem _mapEvent(AuditEventModel event) {
    final details = <AuditLogDetailField>[
      if (event.reason.isNotEmpty)
        AuditLogDetailField(label: 'Reason', value: event.reason),
      ...event.changes.map(
        (change) => AuditLogDetailField(
          label: change.label,
          value: change.displayValue,
        ),
      ),
      if (event.actorEmail.isNotEmpty)
        AuditLogDetailField(label: 'Email', value: event.actorEmail),
      if (event.ip != null && event.ip!.isNotEmpty)
        AuditLogDetailField(label: 'IP address', value: event.ip!),
      if (event.userAgent.isNotEmpty)
        AuditLogDetailField(label: 'Device', value: event.userAgent),
      if (event.objectType.isNotEmpty || event.objectId.isNotEmpty)
        AuditLogDetailField(
          label: 'Record',
          value: <String>[
            if (event.objectType.isNotEmpty) event.objectType,
            if (event.objectId.isNotEmpty) event.objectId,
          ].join(' · '),
        ),
    ];

    return AuditLogEventItem(
      id: event.id,
      actionLabel: event.actionLabel,
      actionTone: event.actionTone,
      areaLabel: event.module,
      recordLabel: event.resolvedRecordLabel,
      dateText: event.dateBs,
      timeText: event.time,
      actorName: event.actorName,
      details: details,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasDateFilter = _fromDate != null || _toDate != null;

    return AuditLogPage(
      totalCount: _totalCount,
      searchController: _searchController,
      actionOptions: _buildActionOptions(),
      selectedActionId: _selectedAction.isEmpty ? null : _selectedAction,
      onActionChanged: (value) {
        final next = value ?? '';
        if (next == _selectedAction) return;
        setState(() => _selectedAction = next);
        _loadEvents(reset: true);
      },
      areaOptions: _buildAreaOptions(),
      selectedAreaId: _selectedModule.isEmpty ? null : _selectedModule,
      onAreaChanged: (value) {
        final next = value ?? '';
        if (next == _selectedModule) return;
        setState(() => _selectedModule = next);
        _loadEvents(reset: true);
      },
      userOptions: _buildUserOptions(),
      selectedUserId: _selectedActor.isEmpty ? null : _selectedActor,
      onUserChanged: (value) {
        final next = value ?? '';
        if (next == _selectedActor) return;
        setState(() => _selectedActor = next);
        _loadEvents(reset: true);
      },
      fromDateText: _fromDate != null
          ? NepaliDateHelper.formatAdAsBsIso(_fromDate!)
          : null,
      toDateText: _toDate != null
          ? NepaliDateHelper.formatAdAsBsIso(_toDate!)
          : null,
      calendarSystemText: hasDateFilter ? 'BS' : null,
      onFromDateTap: () => _pickDate(isFrom: true),
      onToDateTap: () => _pickDate(isFrom: false),
      onFromDateClear: _fromDate != null ? () => _clearDate(isFrom: true) : null,
      onToDateClear: _toDate != null ? () => _clearDate(isFrom: false) : null,
      onSearchChanged: _handleSearchChanged,
      onSearchSubmitted: _handleSearchSubmitted,
      optionsErrorMessage: _optionsErrorMessage,
      onRetryOptions: _loadOptions,
      onClearFilters: _hasActiveFilters ? _clearFilters : null,
      events: _events.map(_mapEvent).toList(growable: false),
      hasMore: _hasMore,
      isLoadingMore: _isLoadingMore,
      onLoadMore: _hasMore ? () => _loadEvents(reset: false) : null,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadInitial,
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          _loadOptions(),
          _loadEvents(reset: true, showLoader: false),
        ]);
      },
    );
  }
}
