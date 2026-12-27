import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/today_api_service.dart';
import '../pages/today_page.dart';
import 'today_appointment_card.dart';
import 'today_doctor_queue_header.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({this.apiService, this.onProfileTap, super.key});

  final TodayApiService? apiService;
  final VoidCallback? onProfileTap;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late final TodayApiService _apiService;
  TodayApiPayload? _payload;
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilterId = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? TodayApiService();
    _loadData();
  }

  Future<void> _loadData({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final payload = await _apiService.fetchToday();
      if (!mounted) return;
      setState(() {
        _payload = payload;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load dashboard data. Please try again.';
      });
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value is! List) return const <Map<String, dynamic>>[];
    return value
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  num _toNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value.trim()) ?? 0;
    return 0;
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  String _str(dynamic value) => value is String ? value.trim() : '';

  String? _resolveBranchName(Map<String, dynamic> options) {
    final branches = _asMapList(options['branches']);
    if (branches.isEmpty) return null;
    final mainBranch = branches.firstWhere(
      (b) => b['is_main'] == true,
      orElse: () => branches.first,
    );
    final name = _str(mainBranch['name']);
    return name.isEmpty ? null : name;
  }

  StatusTone _toneFromString(String raw) {
    return switch (raw.toLowerCase()) {
      'warn' || 'warning' => StatusTone.warning,
      'danger' || 'error' => StatusTone.danger,
      'success' || 'ok' => StatusTone.success,
      'info' => StatusTone.info,
      _ => StatusTone.neutral,
    };
  }

  StatusTone _appointmentTone(String status) {
    return switch (status.toLowerCase()) {
      'in_session' => StatusTone.info,
      'arrived' || 'checked_in' => StatusTone.warning,
      'completed' => StatusTone.success,
      'cancelled' || 'no_show' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
  }

  String _statusLabel(String raw) {
    if (raw.isEmpty) return '';
    return raw.replaceAll('_', ' ');
  }

  bool _matchesQuery(Map<String, dynamic> item) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    final values = item.values
        .where((v) => v is String || v is num)
        .map((v) => v.toString().toLowerCase());
    return values.any((v) => v.contains(query));
  }

  List<Widget> _buildQueueSections({
    required List<Map<String, dynamic>> upcoming,
    required List<Map<String, dynamic>> requests,
    required int newRequestCount,
  }) {
    final sections = <Widget>[];

    final filteredUpcoming = upcoming.where((item) {
      final status = _str(item['status']).toLowerCase();
      final matchesFilter = switch (_selectedFilterId) {
        'booked' => status == 'booked',
        'arrived' => status == 'arrived' || status == 'checked_in',
        'in_session' => status == 'in_session',
        'completed' => status == 'completed',
        _ => true,
      };
      return matchesFilter && _matchesQuery(item);
    }).toList();

    if (filteredUpcoming.isNotEmpty) {
      sections.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const TodayDoctorQueueHeader(label: 'Upcoming'),
            ...List<Widget>.generate(filteredUpcoming.length, (index) {
              final item = filteredUpcoming[index];
              final status = _str(item['status']);
              final patientName = _str(
                item['patient_name'] ?? item['name'] ?? item['patient'],
              );
              final timeLabel = _str(
                item['time'] ?? item['start_time'] ?? item['slot'],
              );
              final codeLabel = _str(item['patient_code'] ?? item['code']);
              final condition = _str(
                item['kind_label'] ?? item['condition'] ?? item['kind'],
              );
              final physio = _str(item['physio_name'] ?? item['physio']);
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < filteredUpcoming.length - 1 ? 12 : 0,
                ),
                child: TodayAppointmentCard(
                  timeLabel: timeLabel,
                  patientCode: codeLabel,
                  statusLabel: _statusLabel(status),
                  statusTone: _appointmentTone(status),
                  patientName: patientName,
                  ageGenderLabel: _str(item['age_gender']),
                  conditionLabel: condition,
                  sessionProgressLabel: physio,
                ),
              );
            }),
          ],
        ),
      );
    }

    final filteredRequests = requests.where(_matchesQuery).toList();
    if (filteredRequests.isNotEmpty) {
      sections.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TodayDoctorQueueHeader(
              label: newRequestCount > 0
                  ? 'Appointment Requests ($newRequestCount)'
                  : 'Appointment Requests',
              icon: Icons.mark_email_unread_outlined,
            ),
            ...List<Widget>.generate(filteredRequests.length, (index) {
              final item = filteredRequests[index];
              final status = _str(item['status']);
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < filteredRequests.length - 1 ? 12 : 0,
                ),
                child: TodayAppointmentCard(
                  timeLabel: _str(item['preferred_date'] ?? item['date']),
                  patientCode: _str(item['phone'] ?? item['code']),
                  statusLabel: _statusLabel(status.isEmpty ? 'new' : status),
                  statusTone: StatusTone.warning,
                  patientName: _str(item['name'] ?? item['patient_name']),
                  ageGenderLabel: '',
                  conditionLabel: _str(
                    item['reason'] ?? item['message'] ?? item['kind'],
                  ),
                  sessionProgressLabel: _str(item['preferred_time']),
                ),
              );
            }),
          ],
        ),
      );
    }

    return sections;
  }

  @override
  Widget build(BuildContext context) {
    final payload = _payload;
    final dashboard = payload?.dashboard ?? const <String, dynamic>{};
    final options = payload?.options ?? const <String, dynamic>{};
    final requests = payload?.requests ?? const <String, dynamic>{};

    final today = _asMap(dashboard['today']);
    final counts = _asMap(today['counts']);
    final money = _asMap(dashboard['money']);
    final month = _asMap(dashboard['month']);
    final alerts = _asMapList(dashboard['alerts']);
    final upcoming = _asMapList(today['upcoming']);
    final requestItems = _asMapList(requests['results']);
    final newRequests = _toInt(requests['new']);

    final totalAppointments = _toInt(today['total']);
    final bookedCount = _toInt(counts['booked']);
    final arrivedCount = _toInt(counts['arrived']);
    final inSessionCount = _toInt(counts['in_session']);
    final completedCount = _toInt(counts['completed']);
    final arrivedTotal = arrivedCount + inSessionCount + completedCount;

    final newPatientsToday = _toInt(today['new_patients']);
    final monthNewPatients = _toInt(month['new_patients']);
    final monthLabel = _str(month['label']);

    final collectedAmount = _toNum(money['collected']);
    final billedAmount = _toNum(money['billed']);
    final outstandingAmount = _toNum(money['outstanding']);
    final outstandingBills = _toInt(money['outstanding_bills']);

    final bsDate = _str(options['today_bs']).isNotEmpty
        ? _str(options['today_bs'])
        : _str(dashboard['today_bs']);
    final adDate = _str(options['today']);

    final alertCount = alerts.fold<int>(
      0,
      (sum, alert) => sum + _toInt(alert['count']),
    );
    final notificationCount = alertCount + newRequests;

    Widget? banner;
    if (alerts.isNotEmpty) {
      final firstAlert = alerts.first;
      final text = _str(firstAlert['text']);
      if (text.isNotEmpty) {
        banner = AppBanner(
          title: text,
          tone: _toneFromString(_str(firstAlert['tone'])),
        );
      }
    }

    final filterOptions = payload == null
        ? const <AppChipOption<String>>[]
        : <AppChipOption<String>>[
            AppChipOption<String>(
              value: 'all',
              label: 'All $totalAppointments',
            ),
            AppChipOption<String>(
              value: 'booked',
              label: 'Booked $bookedCount',
            ),
            AppChipOption<String>(
              value: 'arrived',
              label: 'Arrived $arrivedCount',
            ),
            AppChipOption<String>(
              value: 'in_session',
              label: 'In Session $inSessionCount',
            ),
            AppChipOption<String>(
              value: 'completed',
              label: 'Completed $completedCount',
            ),
          ];

    final hasFiltersApplied =
        _selectedFilterId != 'all' || _searchQuery.trim().isNotEmpty;

    return TodayPage(
      bsDate: bsDate,
      adDate: adDate.isEmpty ? null : adDate,
      branchName: _resolveBranchName(options),
      hasUnreadNotifications: notificationCount > 0,
      unreadNotificationCount: notificationCount > 0 ? notificationCount : null,
      banner: banner,
      onProfileTap: widget.onProfileTap,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: () => _loadData(),
      onRefresh: () => _loadData(showLoader: false),
      appointmentsCountText: payload == null ? null : '$totalAppointments',
      appointmentsSubtext: payload == null
          ? null
          : '$arrivedTotal/$totalAppointments arrived',
      newPatientsCountText: payload == null ? null : '$newPatientsToday',
      newPatientsSubtext: payload == null
          ? null
          : (monthLabel.isNotEmpty
                ? '$monthNewPatients in $monthLabel'
                : '$monthNewPatients this month'),
      isNewPatientsPositive: monthNewPatients > 0 || newPatientsToday > 0,
      collectedAmount: payload == null ? null : collectedAmount,
      collectedSubtext: payload == null
          ? null
          : 'Billed ${Money.format(billedAmount, showDecimals: false)}',
      pendingDuesAmount: payload == null ? null : outstandingAmount,
      pendingDuesSubtext: payload == null
          ? null
          : '$outstandingBills ${outstandingBills == 1 ? 'bill' : 'bills'}',
      filterOptions: filterOptions,
      selectedFilterId: _selectedFilterId,
      onFilterChanged: (id) => setState(() => _selectedFilterId = id),
      queueSections: payload == null
          ? const <Widget>[]
          : _buildQueueSections(
              upcoming: upcoming,
              requests: requestItems,
              newRequestCount: newRequests,
            ),
      onSearchChanged: (query) => setState(() => _searchQuery = query),
      onSearchSubmitted: (query) => setState(() => _searchQuery = query),
      onClearSearch: () => setState(() => _searchQuery = ''),
      emptyActionLabel: hasFiltersApplied ? 'Reset filters' : null,
      onEmptyAction: hasFiltersApplied
          ? () => setState(() {
              _selectedFilterId = 'all';
              _searchQuery = '';
            })
          : null,
    );
  }
}
