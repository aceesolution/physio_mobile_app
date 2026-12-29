import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patient_model.dart';
import '../../patients/data/patients_api_service.dart';
import '../../waitlist/data/appointment_options_model.dart';
import '../data/appointment_booking_models.dart';
import '../data/appointments_api_service.dart';
import '../data/book_slot_models.dart';
import 'book_slot_page.dart';

class BookSlotHostPage extends StatefulWidget {
  const BookSlotHostPage({
    this.strings = defaultStrings,
    this.preselectedPatient,
    this.apiService,
    this.patientsApiService,
    super.key,
  });

  static const defaultStrings = BookSlotScreenStrings(
    pageTitle: 'Book slot',
    pageSubtitle: '',
    patientSectionTitle: 'Patient',
    patientSearchHint: 'Search patient by name, ID, or phone...',
    physioSectionTitle: 'Physiotherapist',
    dateSectionTitle: 'Date',
    timeSectionTitle: 'Time',
    confirmBookingLabel: 'Confirm booking',
    emptyPatientsTitle: 'No matching patients',
    emptySlotsTitle: 'No slots available',
    emptySlotsMessage: 'Choose another date, type, or physiotherapist.',
    errorTitle: 'Could not load slots',
    errorRetryLabel: 'Retry',
    clearSearchTooltip: 'Clear search',
    bookingMessage: 'Booking slot...',
  );

  final BookSlotScreenStrings strings;
  final BookSlotPatientOption? preselectedPatient;
  final AppointmentsApiService? apiService;
  final PatientsApiService? patientsApiService;

  @override
  State<BookSlotHostPage> createState() => _BookSlotHostPageState();
}

class _BookSlotHostPageState extends State<BookSlotHostPage> {
  late final AppointmentsApiService _api;
  late final PatientsApiService _patientsApi;
  final _noteController = TextEditingController();

  AppointmentOptionsModel? _options;
  List<BookSlotPatientOption> _patients = const <BookSlotPatientOption>[];
  List<BookSlotPhysioOption> _physios = const <BookSlotPhysioOption>[];
  AppointmentCalendarResponseModel? _calendar;
  AppointmentSlotsResponseModel? _slotsResponse;

  String? _selectedPatientId;
  String? _selectedPhysioId;
  String? _selectedBranchId;
  String _selectedKind = 'session';
  late DateTime _selectedDate;
  String? _selectedSlotTime;

  String _coursePattern = 'single';
  int _courseCount = 6;
  List<int> _courseWeekdays = const <int>[0, 2, 4];

  bool _isLoadingSlots = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _submitError;
  int _slotsRequestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? AppointmentsApiService();
    _patientsApi = widget.patientsApiService ?? PatientsApiService();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    if (widget.preselectedPatient != null) {
      _patients = <BookSlotPatientOption>[widget.preselectedPatient!];
      _selectedPatientId = widget.preselectedPatient!.id;
    }
    _initialize();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatIsoStart(DateTime date, String timeHm) {
    final parts = timeHm.trim().split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 9) : 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final local = DateTime(date.year, date.month, date.day, hour, minute);
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final absMinutes = offset.inMinutes.abs();
    final offH = (absMinutes ~/ 60).toString().padLeft(2, '0');
    final offM = (absMinutes % 60).toString().padLeft(2, '0');

    final y = local.year.toString().padLeft(4, '0');
    final mo = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final mi = local.minute.toString().padLeft(2, '0');
    return '$y-$mo-${d}T$h:$mi:00$sign$offH:$offM';
  }

  BookSlotPatientOption _patientOptionFromModel(PatientModel p) {
    final subtitleParts = <String>[
      if (p.patientCode.isNotEmpty) p.patientCode,
      if (p.ageGenderLabel.isNotEmpty) p.ageGenderLabel,
      if (p.phone.isNotEmpty) p.phone,
    ];
    return BookSlotPatientOption(
      id: p.id,
      name: p.fullName.isNotEmpty ? p.fullName : p.patientCode,
      subtitle: subtitleParts.join(' · '),
    );
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoadingSlots = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _api.fetchOptions(),
        _patientsApi.searchPatients(''),
      ]);
      if (!mounted) return;

      final options = results[0] as AppointmentOptionsModel;
      final patientsRes = results[1] as PatientsResponseModel;

      final parsedPatients = patientsRes.results
          .map(_patientOptionFromModel)
          .toList();
      final preselected = widget.preselectedPatient;
      final mergedPatients =
          preselected != null &&
              !parsedPatients.any((p) => p.id == preselected.id)
          ? <BookSlotPatientOption>[preselected, ...parsedPatients]
          : parsedPatients;

      final physios = options.physios
          .map(
            (p) => BookSlotPhysioOption(id: p.id, name: p.name, subtitle: ''),
          )
          .toList();

      final parsedToday = DateTime.tryParse(options.today);
      final defaultKind = options.kinds.any((k) => k.value == 'session')
          ? 'session'
          : (options.kinds.isNotEmpty ? options.kinds.first.value : 'session');

      setState(() {
        _options = options;
        _patients = mergedPatients;
        _physios = physios;
        _selectedBranchId = options.mainBranch?.id;
        _selectedKind = defaultKind;
        if (parsedToday != null) {
          _selectedDate = DateTime(
            parsedToday.year,
            parsedToday.month,
            parsedToday.day,
          );
        }
        if (_selectedPatientId == null && mergedPatients.isNotEmpty) {
          _selectedPatientId = mergedPatients.first.id;
        }
        if (_selectedPhysioId == null && physios.isNotEmpty) {
          _selectedPhysioId = physios.first.id;
        }
      });

      await _loadCalendarAndSlots();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingSlots = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingSlots = false;
        _errorMessage = 'Unable to load booking options. Please try again.';
      });
    }
  }

  Future<void> _loadCalendarAndSlots() async {
    final requestId = ++_slotsRequestId;
    final dateStr = _formatDate(_selectedDate);
    final branchId = _selectedBranchId;

    if (mounted) {
      setState(() {
        _isLoadingSlots = true;
        _errorMessage = null;
        _selectedSlotTime = null;
      });
    }

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _api.fetchCalendar(start: dateStr, days: 1, branch: branchId),
        _api.fetchSlots(
          date: dateStr,
          kind: _selectedKind,
          branch: branchId,
          physio: _selectedPhysioId,
        ),
      ]);
      if (!mounted || requestId != _slotsRequestId) return;

      final calendar = results[0] as AppointmentCalendarResponseModel;
      final slots = results[1] as AppointmentSlotsResponseModel;

      setState(() {
        _calendar = calendar;
        _slotsResponse = slots;
        _isLoadingSlots = false;
        _errorMessage = null;
        _selectedSlotTime = slots.slots.isNotEmpty ? slots.slots.first : null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _slotsRequestId) return;
      setState(() {
        _isLoadingSlots = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _slotsRequestId) return;
      setState(() {
        _isLoadingSlots = false;
        _errorMessage = 'Unable to load available slots. Please try again.';
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_isSubmitting) return;
    final patientId = _selectedPatientId;
    final slotTime = _selectedSlotTime;
    if (patientId == null || slotTime == null) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final startIso = _formatIsoStart(_selectedDate, slotTime);
    final notes = _noteController.text.trim();

    try {
      String message;
      if (_coursePattern == 'single') {
        final created = await _api.createAppointment(
          patient: patientId,
          physio: _selectedPhysioId,
          branch: _selectedBranchId,
          kind: _selectedKind,
          start: startIso,
          notes: notes,
        );
        message = created.dateBs.isNotEmpty
            ? '${created.dateBs} BS · ${created.time} · ${created.patientName}'
            : '${_formatDate(_selectedDate)} · $slotTime';
      } else {
        final result = await _api.createAppointmentSeries(
          patient: patientId,
          physio: _selectedPhysioId,
          branch: _selectedBranchId,
          kind: _selectedKind,
          start: startIso,
          count: _courseCount,
          pattern: _coursePattern,
          weekdays: _courseWeekdays,
          notes: notes,
        );
        final count = result.appointments.isNotEmpty
            ? result.appointments.length
            : _courseCount;
        message =
            '$count visits booked starting ${_formatDate(_selectedDate)} $slotTime';
      }

      if (!mounted) return;
      Navigator.of(context).pop(message);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = 'Unable to book slot. Please try again.';
      });
    }
  }

  String? get _dateSecondaryText {
    final fromSlots = _slotsResponse?.secondaryLabel ?? '';
    if (fromSlots.isNotEmpty) return fromSlots;
    final day = _calendar?.firstDay;
    if (day == null) return null;
    final parts = <String>[
      if (day.bs.isNotEmpty) '${day.bs} BS',
      if (day.hoursLabel.isNotEmpty) day.hoursLabel,
    ];
    return parts.isNotEmpty ? parts.join(' · ') : null;
  }

  String get _summary {
    final dateStr = _formatDate(_selectedDate);
    final slotLabel = _selectedSlotTime ?? 'Select time';
    final physioName = _physios
        .where((p) => p.id == _selectedPhysioId)
        .map((p) => p.name)
        .firstOrNull;
    final courseLabel = switch (_coursePattern) {
      'daily' => '$_courseCount visits (Daily)',
      'alternate' => '$_courseCount visits (Alternate)',
      'weekdays' => '$_courseCount visits (Weekdays)',
      _ => 'Single visit',
    };
    return <String>[
      dateStr,
      slotLabel,
      if (physioName != null && physioName.isNotEmpty) physioName,
      courseLabel,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final kindOptions =
        (_options?.kinds ?? const <AppointmentKindOptionModel>[])
            .map(
              (k) => AppDropdownOption<String>(
                value: k.value,
                label: k.minutes > 0
                    ? '${k.label} (${k.minutes} min)'
                    : k.label,
              ),
            )
            .toList();

    final slots = (_slotsResponse?.slots ?? const <String>[])
        .map((time) => BookSlotTimeOption(id: time, label: time))
        .toList();

    return BookSlotPage(
      strings: widget.strings,
      patients: _patients,
      selectedPatientId: _selectedPatientId,
      onPatientSelected: (id) => setState(() => _selectedPatientId = id),
      physios: _physios,
      selectedPhysioId: _selectedPhysioId,
      onPhysioSelected: (id) {
        setState(() => _selectedPhysioId = id);
        _loadCalendarAndSlots();
      },
      selectedDate: _selectedDate,
      dateSecondaryText: _dateSecondaryText,
      onDateSelected: (date) {
        setState(() => _selectedDate = date);
        _loadCalendarAndSlots();
      },
      kindOptions: kindOptions,
      selectedKind: _selectedKind,
      onKindSelected: (kind) {
        setState(() => _selectedKind = kind);
        _loadCalendarAndSlots();
      },
      timeSlots: slots,
      selectedSlotId: _selectedSlotTime,
      onSlotSelected: (slot) => setState(() => _selectedSlotTime = slot),
      selectedCoursePattern: _coursePattern,
      onCoursePatternSelected: (pattern) =>
          setState(() => _coursePattern = pattern),
      courseCount: _courseCount,
      onCourseCountChanged: (count) => setState(() => _courseCount = count),
      selectedCourseWeekdays: _courseWeekdays,
      onCourseWeekdaysChanged: (days) => setState(() => _courseWeekdays = days),
      noteController: _noteController,
      summaryText: _summary,
      isLoadingSlots: _isLoadingSlots,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onRetry: _options == null ? _initialize : _loadCalendarAndSlots,
      banner: _submitError != null && _submitError!.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AppBanner(title: _submitError!, tone: StatusTone.danger),
            )
          : null,
      onConfirmBooking: _confirmBooking,
    );
  }
}
