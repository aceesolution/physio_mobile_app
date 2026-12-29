import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../../appointments/data/appointment_booking_models.dart';
import '../../appointments/data/appointments_api_service.dart';
import '../../dashboard/data/dashboard_model.dart';
import '../data/today_api_service.dart';
import '../pages/today_page.dart';
import 'today_appointment_card.dart';
import 'today_doctor_queue_header.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({
    this.apiService,
    this.appointmentsApiService,
    this.onProfileTap,
    super.key,
  });

  final TodayApiService? apiService;
  final AppointmentsApiService? appointmentsApiService;
  final VoidCallback? onProfileTap;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late final TodayApiService _apiService;
  late final AppointmentsApiService _appointmentsApi;
  TodayApiPayload? _payload;
  List<AppointmentModel> _todayAppointments = <AppointmentModel>[];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilterId = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? TodayApiService();
    _appointmentsApi =
        widget.appointmentsApiService ?? AppointmentsApiService();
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
        _todayAppointments = List<AppointmentModel>.of(
          payload.calendar?.appointments ?? const <AppointmentModel>[],
        );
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

  Future<void> _updateStatus(
    AppointmentModel appointment,
    String newStatus, {
    String reason = '',
  }) async {
    try {
      final updated = await _appointmentsApi.updateAppointmentStatus(
        id: appointment.id,
        status: newStatus,
        reason: reason,
      );
      if (!mounted) return;
      setState(() {
        _todayAppointments = _todayAppointments
            .map((a) => a.id == updated.id ? updated : a)
            .toList();
      });
      AppSnackbar.success(
        context,
        message: 'Marked as ${updated.statusLabel}.',
      );
      _loadData(showLoader: false);
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(
        context,
        message: 'Unable to update appointment status.',
      );
    }
  }

  Future<void> _handleCancel(AppointmentModel appointment) async {
    final reason = await AppReasonDialog.show(
      context,
      title: 'Cancel appointment',
      message: 'Enter a reason for cancelling ${appointment.patientName}.',
      reasonLabel: 'Reason',
      reasonHint: 'Enter reason...',
      confirmLabel: 'Cancel visit',
      cancelLabel: 'Keep',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Enter at least 2 characters.',
      minLength: 2,
      maxLength: 255,
      isDestructive: true,
    );
    if (!mounted || reason == null || reason.isEmpty) return;
    await _updateStatus(appointment, 'cancelled', reason: reason);
  }

  Future<void> _openAppointmentDetail(AppointmentModel summary) async {
    await AppBottomSheet.show<void>(
      context,
      title: summary.patientName.isNotEmpty
          ? summary.patientName
          : 'Appointment details',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => _TodayAppointmentDetailSheet(
        initial: summary,
        api: _appointmentsApi,
        onStatusUpdated: (updated) {
          if (!mounted) return;
          setState(() {
            _todayAppointments = _todayAppointments
                .map((a) => a.id == updated.id ? updated : a)
                .toList();
          });
          _loadData(showLoader: false);
        },
      ),
    );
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

  StatusTone _upcomingTone(String status) {
    return switch (status.toLowerCase()) {
      'in_session' => StatusTone.info,
      'arrived' || 'checked_in' => StatusTone.warning,
      'completed' => StatusTone.success,
      'cancelled' || 'no_show' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
  }

  String _str(dynamic value) => value is String ? value.trim() : '';

  bool _matchesText(Iterable<String> fields) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(query));
  }

  List<Widget> _buildQueueSections(TodayApiPayload payload) {
    final sections = <Widget>[];

    if (_todayAppointments.isNotEmpty) {
      final filtered = _todayAppointments.where((a) {
        final status = a.status.trim().toLowerCase();
        final matchesFilter = switch (_selectedFilterId) {
          'booked' => status == 'booked',
          'arrived' => status == 'arrived',
          'in_session' => status == 'in_session',
          'completed' => status == 'completed',
          'cancelled' => status == 'cancelled',
          'no_show' => status == 'no_show',
          _ => true,
        };
        return matchesFilter &&
            _matchesText(<String>[
              a.patientName,
              a.patientCode,
              a.patientPhone,
              a.physioName,
              a.kindLabel,
              a.time,
            ]);
      }).toList();

      if (filtered.isNotEmpty) {
        sections.add(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TodayDoctorQueueHeader(
                label: "Today's Queue (${filtered.length})",
              ),
              ...List<Widget>.generate(filtered.length, (index) {
                final a = filtered[index];
                final statusLower = a.status.trim().toLowerCase();

                String? secondaryLabel;
                String? primaryLabel;
                VoidCallback? onSecondary;
                VoidCallback? onPrimary;

                switch (statusLower) {
                  case 'booked':
                    secondaryLabel = 'Cancel';
                    onSecondary = () => _handleCancel(a);
                    primaryLabel = 'Check In';
                    onPrimary = () => _updateStatus(a, 'arrived');
                  case 'arrived':
                    secondaryLabel = 'Cancel';
                    onSecondary = () => _handleCancel(a);
                    primaryLabel = 'Start Session';
                    onPrimary = () => _updateStatus(a, 'in_session');
                  case 'in_session':
                    primaryLabel = 'Complete';
                    onPrimary = () => _updateStatus(a, 'completed');
                  default:
                    break;
                }

                final progressParts = <String>[
                  if (a.physioName.isNotEmpty) a.physioName,
                  if (a.course != null) 'Visit ${a.course!.label}',
                  if (a.package != null && a.package!.label.isNotEmpty)
                    'Pkg ${a.package!.label}',
                ];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < filtered.length - 1 ? 12 : 0,
                  ),
                  child: TodayAppointmentCard(
                    timeLabel: a.timeRangeLabel,
                    patientCode: a.patientCode,
                    statusLabel: a.statusLabel,
                    statusTone: a.statusTone,
                    statusIcon: a.statusIcon,
                    patientName: a.patientName,
                    ageGenderLabel: '',
                    conditionLabel: a.kindLabel,
                    sessionProgressLabel: progressParts.join(' · '),
                    secondaryActionLabel: secondaryLabel,
                    primaryActionLabel: primaryLabel,
                    onSecondaryAction: onSecondary,
                    onPrimaryAction: onPrimary,
                    onTap: () => _openAppointmentDetail(a),
                  ),
                );
              }),
            ],
          ),
        );
      }
    } else if (payload.dashboard.today.upcoming.isNotEmpty) {
      final filteredUpcoming = payload.dashboard.today.upcoming.where((item) {
        final status = item.status.trim().toLowerCase();
        final matchesFilter = switch (_selectedFilterId) {
          'booked' => status == 'booked',
          'arrived' => status == 'arrived' || status == 'checked_in',
          'in_session' => status == 'in_session',
          'completed' => status == 'completed',
          'cancelled' => status == 'cancelled',
          'no_show' => status == 'no_show',
          _ => true,
        };
        return matchesFilter &&
            _matchesText(<String>[item.patientName, item.time, item.status]);
      }).toList();

      if (filteredUpcoming.isNotEmpty) {
        sections.add(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const TodayDoctorQueueHeader(label: 'Upcoming'),
              ...List<Widget>.generate(filteredUpcoming.length, (index) {
                final item = filteredUpcoming[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < filteredUpcoming.length - 1 ? 12 : 0,
                  ),
                  child: TodayAppointmentCard(
                    timeLabel: item.time,
                    patientCode: '',
                    statusLabel: item.status.replaceAll('_', ' '),
                    statusTone: _upcomingTone(item.status),
                    patientName: item.patientName,
                    ageGenderLabel: '',
                    conditionLabel: '',
                    sessionProgressLabel: '',
                  ),
                );
              }),
            ],
          ),
        );
      }
    }

    final todayClasses = payload.calendar?.classes ?? const [];
    final filteredClasses = todayClasses.where((c) {
      return _matchesText(<String>[c.title, c.physioName, c.time]);
    }).toList();
    if (filteredClasses.isNotEmpty) {
      sections.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TodayDoctorQueueHeader(
              label: "Today's Classes (${filteredClasses.length})",
              icon: Icons.groups_outlined,
            ),
            ...List<Widget>.generate(filteredClasses.length, (index) {
              final c = filteredClasses[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < filteredClasses.length - 1 ? 12 : 0,
                ),
                child: TodayAppointmentCard(
                  timeLabel: c.timeRangeLabel,
                  patientCode: c.occupancyLabel,
                  statusLabel: c.statusLabel,
                  statusTone: c.statusTone,
                  statusIcon: Icons.groups_outlined,
                  patientName: c.title,
                  ageGenderLabel: '',
                  conditionLabel: c.branchName,
                  sessionProgressLabel: c.physioName,
                ),
              );
            }),
          ],
        ),
      );
    }

    final requestItems = payload.requests.results.where((item) {
      return _matchesText(
        item.values.where((v) => v is String || v is num).map((v) => '$v'),
      );
    }).toList();
    if (requestItems.isNotEmpty) {
      sections.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TodayDoctorQueueHeader(
              label: payload.requests.newCount > 0
                  ? 'Appointment Requests (${payload.requests.newCount})'
                  : 'Appointment Requests',
              icon: Icons.mark_email_unread_outlined,
            ),
            ...List<Widget>.generate(requestItems.length, (index) {
              final item = requestItems[index];
              final status = _str(item['status']);
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < requestItems.length - 1 ? 12 : 0,
                ),
                child: TodayAppointmentCard(
                  timeLabel: _str(item['preferred_date'] ?? item['date']),
                  patientCode: _str(item['phone'] ?? item['code']),
                  statusLabel: status.isEmpty
                      ? 'new'
                      : status.replaceAll('_', ' '),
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
    final DashboardModel? dashboard = payload?.dashboard;
    final counts = dashboard?.today.counts;
    final money = dashboard?.money;
    final month = dashboard?.month;
    final alerts = dashboard?.alerts ?? const <DashboardAlertModel>[];

    final totalAppointments = dashboard?.today.total ?? 0;
    final bookedCount = counts?.booked ?? 0;
    final arrivedCount = counts?.arrived ?? 0;
    final inSessionCount = counts?.inSession ?? 0;
    final completedCount = counts?.completed ?? 0;
    final cancelledCount = counts?.cancelled ?? 0;
    final noShowCount = counts?.noShow ?? 0;
    final arrivedTotal = arrivedCount + inSessionCount + completedCount;

    final newPatientsToday = dashboard?.today.newPatients ?? 0;
    final monthNewPatients = month?.newPatients ?? 0;
    final monthLabel = month?.label ?? '';

    final collectedAmount = money?.collected ?? 0;
    final billedAmount = money?.billed ?? 0;
    final outstandingAmount = money?.outstanding ?? 0;
    final outstandingBills = money?.outstandingBills ?? 0;

    final bsDate = (payload?.options.todayBs.isNotEmpty ?? false)
        ? payload!.options.todayBs
        : (dashboard?.todayBs ?? '');
    final adDate = payload?.options.today ?? '';

    final alertCount = alerts.fold<int>(0, (sum, alert) => sum + alert.count);
    final notificationCount = alertCount + (payload?.requests.newCount ?? 0);

    Widget? banner;
    if (alerts.isNotEmpty) {
      final firstAlert = alerts.first;
      if (firstAlert.text.isNotEmpty) {
        banner = AppBanner(
          title: firstAlert.text,
          tone: _toneFromString(firstAlert.tone),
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
              label: 'Checked In $arrivedCount',
            ),
            AppChipOption<String>(
              value: 'in_session',
              label: 'In Session $inSessionCount',
            ),
            AppChipOption<String>(
              value: 'completed',
              label: 'Completed $completedCount',
            ),
            AppChipOption<String>(
              value: 'cancelled',
              label: 'Cancelled $cancelledCount',
            ),
            AppChipOption<String>(
              value: 'no_show',
              label: 'No-show $noShowCount',
            ),
          ];

    final hasFiltersApplied =
        _selectedFilterId != 'all' || _searchQuery.trim().isNotEmpty;

    return TodayPage(
      bsDate: bsDate,
      adDate: adDate.isEmpty ? null : adDate,
      branchName: payload?.options.mainBranch?.name,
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
          : _buildQueueSections(payload),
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

class _TodayAppointmentDetailSheet extends StatefulWidget {
  const _TodayAppointmentDetailSheet({
    required this.initial,
    required this.api,
    required this.onStatusUpdated,
  });

  final AppointmentModel initial;
  final AppointmentsApiService api;
  final ValueChanged<AppointmentModel> onStatusUpdated;

  @override
  State<_TodayAppointmentDetailSheet> createState() =>
      _TodayAppointmentDetailSheetState();
}

class _TodayAppointmentDetailSheetState
    extends State<_TodayAppointmentDetailSheet> {
  late AppointmentModel _detail;
  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _detail = widget.initial;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final fetched = await widget.api.fetchAppointmentDetail(_detail.id);
      if (!mounted) return;
      setState(() {
        _detail = fetched;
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
        _errorMessage = 'Could not load latest appointment details.';
      });
    }
  }

  Future<void> _setStatus(String status) async {
    if (_isUpdating) return;
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });
    try {
      final updated = await widget.api.updateAppointmentStatus(
        id: _detail.id,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        _detail = updated;
        _isUpdating = false;
      });
      widget.onStatusUpdated(updated);
      AppSnackbar.success(
        context,
        message: 'Marked as ${updated.statusLabel}.',
      );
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
        _errorMessage = 'Unable to update status.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final statusLower = _detail.status.trim().toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            StatusBadge(label: _detail.statusLabel, tone: _detail.statusTone),
            if (_isLoading) ...<Widget>[
              const SizedBox(width: AppSpacing.s12),
              SizedBox.square(
                dimension: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.brandPrimary,
                ),
              ),
            ],
          ],
        ),
        const AppGap.s12(),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: KeyValueList(
            items: <KeyValueItem>[
              if (_detail.patientCode.isNotEmpty)
                KeyValueItem(label: 'Patient ID', value: _detail.patientCode),
              if (_detail.patientPhone.isNotEmpty)
                KeyValueItem(label: 'Phone', value: _detail.patientPhone),
              if (_detail.displayDate.isNotEmpty)
                KeyValueItem(label: 'Date', value: _detail.displayDate),
              if (_detail.timeRangeLabel.isNotEmpty)
                KeyValueItem(label: 'Time', value: _detail.timeRangeLabel),
              if (_detail.kindLabel.isNotEmpty)
                KeyValueItem(label: 'Type', value: _detail.kindLabel),
              if (_detail.physioName.isNotEmpty)
                KeyValueItem(label: 'Physio', value: _detail.physioName),
              if (_detail.course != null)
                KeyValueItem(label: 'Course', value: _detail.course!.label),
              if (_detail.package != null && _detail.package!.label.isNotEmpty)
                KeyValueItem(
                  label: 'Package',
                  value: '${_detail.package!.name} (${_detail.package!.label})',
                ),
              if (_detail.bill != null)
                KeyValueItem(
                  label: 'Invoice',
                  value: _detail.bill!.displayLabel,
                ),
            ],
          ),
        ),
        if (_detail.notes.isNotEmpty) ...<Widget>[
          const AppGap.s12(),
          AppBanner(title: _detail.notes, tone: StatusTone.neutral),
        ],
        if (_detail.cancelReason.isNotEmpty) ...<Widget>[
          const AppGap.s12(),
          AppBanner(
            title: 'Cancelled: ${_detail.cancelReason}',
            tone: StatusTone.danger,
          ),
        ],
        if (_errorMessage != null) ...<Widget>[
          const AppGap.s12(),
          AppBanner(title: _errorMessage!, tone: StatusTone.danger),
        ],
        if (statusLower == 'booked' ||
            statusLower == 'arrived' ||
            statusLower == 'in_session') ...<Widget>[
          const AppGap.s16(),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              if (statusLower == 'booked')
                AppButton(
                  label: 'Check In',
                  size: AppButtonSize.compact,
                  isLoading: _isUpdating,
                  onPressed: _isUpdating ? null : () => _setStatus('arrived'),
                ),
              if (statusLower == 'arrived')
                AppButton(
                  label: 'Start Session',
                  size: AppButtonSize.compact,
                  isLoading: _isUpdating,
                  onPressed: _isUpdating
                      ? null
                      : () => _setStatus('in_session'),
                ),
              if (statusLower == 'in_session')
                AppButton(
                  label: 'Complete',
                  size: AppButtonSize.compact,
                  isLoading: _isUpdating,
                  onPressed: _isUpdating ? null : () => _setStatus('completed'),
                ),
              if (statusLower == 'booked' || statusLower == 'arrived')
                AppButton(
                  label: 'No-show',
                  variant: AppButtonVariant.warningOutline,
                  size: AppButtonSize.compact,
                  onPressed: _isUpdating ? null : () => _setStatus('no_show'),
                ),
            ],
          ),
        ],
        const AppGap.s16(),
      ],
    );
  }
}
