import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../waitlist/data/appointment_options_model.dart';
import '../data/appointment_booking_models.dart';
import '../data/appointments_api_service.dart';
import '../data/appointments_view_models.dart';
import '../pages/appointments_page.dart';

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({this.apiService, this.onProfileTap, super.key});

  final AppointmentsApiService? apiService;
  final VoidCallback? onProfileTap;

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  static const _strings = AppointmentsScreenStrings(
    clinicTitle: 'Appointments',
    pageTitle: 'Appointments',
    physioPickerTitle: 'Select Physiotherapist',
    physioPickerHint: 'All Physiotherapists',
    physioSearchHint: 'Search physiotherapist...',
    physioEmptyMessage: 'No matching physiotherapists',
    emptyTitle: 'No appointments found',
    emptyMessage: 'Try switching the date, physiotherapist, or status filter.',
    emptyActionLabel: 'Reset filters',
    errorTitle: 'Could not load appointments',
    errorRetryLabel: 'Retry',
    notificationsTooltip: 'Notifications',
  );

  static const _statusFilters = <AppointmentFilterOption>[
    AppointmentFilterOption(id: 'all', label: 'All'),
    AppointmentFilterOption(id: 'booked', label: 'Booked'),
    AppointmentFilterOption(id: 'arrived', label: 'Checked In'),
    AppointmentFilterOption(id: 'in_session', label: 'In Session'),
    AppointmentFilterOption(id: 'completed', label: 'Completed'),
    AppointmentFilterOption(id: 'cancelled', label: 'Cancelled'),
    AppointmentFilterOption(id: 'no_show', label: 'No-show'),
  ];

  static const _weekdayNames = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late final AppointmentsApiService _api;
  AppointmentOptionsModel? _options;
  List<AppointmentDayOption> _days = const <AppointmentDayOption>[];
  List<AppointmentModel> _appointments = <AppointmentModel>[];

  String _selectedDayId = '';
  String _selectedPhysioId = 'all';
  String _selectedStatus = 'all';

  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? AppointmentsApiService();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _api.fetchOptions(),
        _api.fetchAppointments(page: 1),
      ]);
      if (!mounted) return;

      final options = results[0] as AppointmentOptionsModel;
      final response = results[1] as AppointmentsResponseModel;

      setState(() {
        _options = options;
        _appointments = List<AppointmentModel>.of(response.results);
        _currentPage = 1;
        _hasMore = response.next != null && response.next!.isNotEmpty;
        _isLoading = false;
        _errorMessage = null;
      });

      _loadCalendarStrip(options);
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
        _errorMessage = 'Unable to load appointments. Please try again.';
      });
    }
  }

  Future<void> _loadCalendarStrip(AppointmentOptionsModel options) async {
    try {
      final calendar = await _api.fetchCalendar(
        start: options.today,
        days: 7,
        branch: options.mainBranch?.id,
      );
      if (!mounted) return;
      final dayOptions = calendar.days.map((day) {
        final parsed = DateTime.tryParse(day.date);
        final weekday = parsed != null ? _weekdayNames[parsed.weekday - 1] : '';
        final adLabel = parsed != null
            ? '${parsed.day} ${_monthNames[parsed.month - 1]}'
            : day.date;
        final bsParts = day.bs.split('-');
        final bsDay = bsParts.length == 3 ? bsParts[2] : day.bs;
        return AppointmentDayOption(
          id: day.date,
          weekdayLabel: weekday,
          bsDayLabel: bsDay,
          adDateLabel: adLabel,
        );
      }).toList();
      setState(() => _days = dayOptions);
    } catch (_) {
      // Calendar strip is supplemental; do not block appointments list.
    }
  }

  Future<void> _fetchPage({required int page, bool append = false}) async {
    final requestId = ++_requestId;
    if (mounted) {
      setState(() {
        if (append) {
          _isLoadingMore = true;
        } else {
          _isLoading = _appointments.isEmpty;
          _errorMessage = null;
        }
      });
    }

    try {
      final response = await _api.fetchAppointments(
        page: page,
        from: _selectedDayId.isNotEmpty ? _selectedDayId : null,
        to: _selectedDayId.isNotEmpty ? _selectedDayId : null,
        physio: _selectedPhysioId != 'all' ? _selectedPhysioId : null,
        status: _selectedStatus != 'all' ? _selectedStatus : null,
      );
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _appointments = append
            ? <AppointmentModel>[..._appointments, ...response.results]
            : List<AppointmentModel>.of(response.results);
        _currentPage = page;
        _hasMore = response.next != null && response.next!.isNotEmpty;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (!append) _errorMessage = error.message;
      });
      if (append) AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        if (!append) {
          _errorMessage = 'Unable to load appointments. Please try again.';
        }
      });
    }
  }

  Future<void> _updateStatus(
    AppointmentModel appointment,
    String newStatus, {
    String reason = '',
  }) async {
    try {
      final updated = await _api.updateAppointmentStatus(
        id: appointment.id,
        status: newStatus,
        reason: reason,
      );
      if (!mounted) return;
      setState(() {
        _appointments = _appointments
            .map((a) => a.id == updated.id ? updated : a)
            .toList();
      });
      AppSnackbar.success(
        context,
        message: 'Marked as ${updated.statusLabel}.',
      );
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

  Future<void> _openDetailSheet(AppointmentModel summary) async {
    await AppBottomSheet.show<void>(
      context,
      title: summary.patientName.isNotEmpty
          ? summary.patientName
          : 'Appointment details',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => _AppointmentDetailSheet(
        appointmentId: summary.id,
        initial: summary,
        api: _api,
        onStatusUpdated: (updated) {
          if (!mounted) return;
          setState(() {
            _appointments = _appointments
                .map((a) => a.id == updated.id ? updated : a)
                .toList();
          });
        },
      ),
    );
  }

  AppointmentListItem _mapToCardItem(AppointmentModel a) {
    final statusLower = a.status.trim().toLowerCase();
    final progressParts = <String>[
      if (a.course != null) 'Visit ${a.course!.label}',
      if (a.package != null && a.package!.label.isNotEmpty)
        'Pkg ${a.package!.label}',
      if (a.bill != null && a.bill!.displayLabel.isNotEmpty)
        a.bill!.displayLabel,
    ];

    String? secondaryLabel;
    AppButtonVariant secondaryVariant = AppButtonVariant.secondary;
    String? primaryLabel;

    switch (statusLower) {
      case 'booked':
        secondaryLabel = 'Cancel';
        secondaryVariant = AppButtonVariant.dangerOutline;
        primaryLabel = 'Check In';
      case 'arrived':
        secondaryLabel = 'Cancel';
        secondaryVariant = AppButtonVariant.dangerOutline;
        primaryLabel = 'Start Session';
      case 'in_session':
        primaryLabel = 'Complete';
      default:
        break;
    }

    final conditionParts = <String>[
      if (a.kindLabel.isNotEmpty) a.kindLabel,
      if (a.physioName.isNotEmpty) a.physioName,
    ];

    return AppointmentListItem(
      id: a.id,
      timeLabel: a.timeRangeLabel,
      patientCode: a.patientCode,
      statusLabel: a.statusLabel,
      statusTone: a.statusTone,
      statusIcon: a.statusIcon,
      patientName: a.patientName,
      ageGenderLabel: '',
      conditionLabel: conditionParts.join(' · '),
      sessionProgressLabel: progressParts.join(' · '),
      arrivalInfoLabel: a.cancelReason.isNotEmpty
          ? 'Cancelled: ${a.cancelReason}'
          : (a.notes.isNotEmpty ? a.notes : null),
      secondaryActionLabel: secondaryLabel,
      secondaryActionVariant: secondaryVariant,
      primaryActionLabel: primaryLabel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final branchName = options?.mainBranch?.name ?? '';
    final bsMonthYear = options?.todayBs.isNotEmpty == true
        ? '${options!.todayBs} BS'
        : '';
    final adMonthYear = options?.today ?? '';

    final physioOptions = <AppPickerOption<String>>[
      const AppPickerOption<String>(
        value: 'all',
        label: 'All Physiotherapists',
      ),
      ...(options?.physios ?? const <AppointmentPhysioOptionModel>[]).map(
        (p) => AppPickerOption<String>(value: p.id, label: p.name),
      ),
    ];

    final cardItems = _appointments.map(_mapToCardItem).toList();

    return AppointmentsPage(
      strings: _strings,
      branchName: branchName,
      userName: '',
      onProfileTap: widget.onProfileTap,
      bsMonthYear: bsMonthYear,
      adMonthYear: adMonthYear,
      days: _days,
      selectedDayId: _selectedDayId,
      onDaySelected: (dayId) {
        setState(() {
          _selectedDayId = _selectedDayId == dayId ? '' : dayId;
        });
        _fetchPage(page: 1);
      },
      physioOptions: physioOptions,
      selectedPhysioId: _selectedPhysioId,
      onPhysioChanged: (id) {
        setState(() => _selectedPhysioId = id ?? 'all');
        _fetchPage(page: 1);
      },
      filterOptions: _statusFilters,
      selectedFilterId: _selectedStatus,
      onFilterChanged: (status) {
        setState(() => _selectedStatus = status);
        _fetchPage(page: 1);
      },
      appointments: cardItems,
      isLoading: _isLoading,
      isLoadingMore: _isLoadingMore,
      errorMessage: _errorMessage,
      onRetry: _options == null ? _initialize : () => _fetchPage(page: 1),
      onLoadMore: _hasMore && !_isLoadingMore && !_isLoading
          ? () => _fetchPage(page: _currentPage + 1, append: true)
          : null,
      onEmptyAction: () {
        setState(() {
          _selectedDayId = '';
          _selectedPhysioId = 'all';
          _selectedStatus = 'all';
        });
        _fetchPage(page: 1);
      },
      onAppointmentTap: (item) {
        final match = _appointments.where((a) => a.id == item.id).firstOrNull;
        if (match != null) _openDetailSheet(match);
      },
      onSecondaryActionTap: (item) {
        final match = _appointments.where((a) => a.id == item.id).firstOrNull;
        if (match != null) _handleCancel(match);
      },
      onPrimaryActionTap: (item) {
        final match = _appointments.where((a) => a.id == item.id).firstOrNull;
        if (match == null) return;
        final nextStatus = switch (match.status.trim().toLowerCase()) {
          'booked' => 'arrived',
          'arrived' => 'in_session',
          'in_session' => 'completed',
          _ => null,
        };
        if (nextStatus != null) _updateStatus(match, nextStatus);
      },
      onRefresh: () => _fetchPage(page: 1),
    );
  }
}

class _AppointmentDetailSheet extends StatefulWidget {
  const _AppointmentDetailSheet({
    required this.appointmentId,
    required this.initial,
    required this.api,
    required this.onStatusUpdated,
  });

  final String appointmentId;
  final AppointmentModel initial;
  final AppointmentsApiService api;
  final ValueChanged<AppointmentModel> onStatusUpdated;

  @override
  State<_AppointmentDetailSheet> createState() =>
      _AppointmentDetailSheetState();
}

class _AppointmentDetailSheetState extends State<_AppointmentDetailSheet> {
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
      final fetched = await widget.api.fetchAppointmentDetail(
        widget.appointmentId,
      );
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

  Future<void> _setStatus(String status, {String reason = ''}) async {
    if (_isUpdating) return;
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });
    try {
      final updated = await widget.api.updateAppointmentStatus(
        id: _detail.id,
        status: status,
        reason: reason,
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
              if (_detail.branchName.isNotEmpty)
                KeyValueItem(label: 'Branch', value: _detail.branchName),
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
