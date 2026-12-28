import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patient_model.dart';
import '../../patients/data/patients_api_service.dart';
import '../data/appointment_options_model.dart';
import '../data/waitlist_api_service.dart';
import '../data/waitlist_model.dart';

class AddWaitlistSheet extends StatefulWidget {
  const AddWaitlistSheet({
    this.waitlistApiService,
    this.patientsApiService,
    super.key,
  });

  final WaitlistApiService? waitlistApiService;
  final PatientsApiService? patientsApiService;

  static Future<WaitlistEntryModel?> show(
    BuildContext context, {
    WaitlistApiService? waitlistApiService,
    PatientsApiService? patientsApiService,
  }) {
    return AppBottomSheet.show<WaitlistEntryModel>(
      context,
      title: 'Add to waitlist',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => AddWaitlistSheet(
        waitlistApiService: waitlistApiService,
        patientsApiService: patientsApiService,
      ),
    );
  }

  @override
  State<AddWaitlistSheet> createState() => _AddWaitlistSheetState();
}

class _AddWaitlistSheetState extends State<AddWaitlistSheet> {
  static const _anyPhysioValue = '';

  static const _timeOfDayOptions = <AppDropdownOption<String>>[
    AppDropdownOption<String>(value: 'any', label: 'Any time'),
    AppDropdownOption<String>(value: 'morning', label: 'Morning (before 12)'),
    AppDropdownOption<String>(value: 'afternoon', label: 'Afternoon (12 to 4)'),
    AppDropdownOption<String>(value: 'evening', label: 'Evening (after 4)'),
  ];

  // Python weekday indices required by POST /waitlist (Monday = 0 .. Sunday = 6).
  static const _weekdayOptions = <AppChipOption<int>>[
    AppChipOption<int>(value: 0, label: 'Mon'),
    AppChipOption<int>(value: 1, label: 'Tue'),
    AppChipOption<int>(value: 2, label: 'Wed'),
    AppChipOption<int>(value: 3, label: 'Thu'),
    AppChipOption<int>(value: 4, label: 'Fri'),
    AppChipOption<int>(value: 5, label: 'Sat'),
    AppChipOption<int>(value: 6, label: 'Sun'),
  ];

  final _noteController = TextEditingController();

  late final WaitlistApiService _waitlistApi;
  late final PatientsApiService _patientsApi;

  List<PatientModel> _patients = <PatientModel>[];
  bool _isLoadingPatients = true;
  String? _patientsError;

  AppointmentOptionsModel? _options;
  bool _isLoadingOptions = true;
  String? _optionsError;

  String? _selectedPatientId;
  String? _patientValidationError;
  String? _kindValidationError;
  String _selectedPhysioId = _anyPhysioValue;
  String? _selectedKind;
  String? _selectedBranchId;
  String _selectedWhen = 'any';
  Set<int> _selectedWeekdays = <int>{};
  DateTime? _notBefore;
  DateTime? _notAfter;

  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _waitlistApi = widget.waitlistApiService ?? WaitlistApiService();
    _patientsApi = widget.patientsApiService ?? PatientsApiService();
    _loadPatients();
    _loadAppointmentOptions();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadPatients() async {
    if (mounted) {
      setState(() {
        _isLoadingPatients = true;
        _patientsError = null;
      });
    }

    try {
      final response = await _patientsApi.fetchPatients(page: 1);
      if (!mounted) return;
      setState(() {
        _patients = List<PatientModel>.of(response.results);
        _isLoadingPatients = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingPatients = false;
        _patientsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingPatients = false;
        _patientsError = 'Unable to load patients. Tap to retry.';
      });
    }
  }

  Future<void> _loadAppointmentOptions() async {
    if (mounted) {
      setState(() {
        _isLoadingOptions = true;
        _optionsError = null;
      });
    }

    try {
      final options = await _waitlistApi.fetchAppointmentOptions();
      if (!mounted) return;
      setState(() {
        _options = options;
        _isLoadingOptions = false;
        if (options.kinds.isNotEmpty) {
          final hasSession = options.kinds.any((k) => k.value == 'session');
          _selectedKind = hasSession ? 'session' : options.kinds.first.value;
        }
        _selectedBranchId = options.mainBranch?.id;
        _selectedPhysioId = _anyPhysioValue;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingOptions = false;
        _optionsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingOptions = false;
        _optionsError = 'Unable to load appointment options.';
      });
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate({required bool isStart}) async {
    if (_isSubmitting) return;
    final now = DateTime.now();
    final initial = (isStart ? _notBefore : _notAfter) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _notBefore = picked;
      } else {
        _notAfter = picked;
      }
    });
  }

  Future<void> _handleSave() async {
    if (_isSubmitting) return;
    final patientId = _selectedPatientId?.trim() ?? '';
    final kind = _selectedKind?.trim() ?? '';

    if (patientId.isEmpty) {
      setState(() => _patientValidationError = 'Please select a patient.');
      return;
    }
    if (kind.isEmpty) {
      setState(() => _kindValidationError = 'Please select a visit type.');
      return;
    }

    setState(() {
      _patientValidationError = null;
      _kindValidationError = null;
      _isSubmitting = true;
      _submitError = null;
    });

    final sortedWeekdays = _selectedWeekdays.toList()..sort();

    try {
      final created = await _waitlistApi.createWaitlist(
        patient: patientId,
        physio: _selectedPhysioId == _anyPhysioValue ? null : _selectedPhysioId,
        branch: _selectedBranchId,
        kind: kind,
        weekdays: sortedWeekdays,
        when: _selectedWhen,
        fromDate: _formatDate(_notBefore),
        untilDate: _formatDate(_notAfter),
        note: _noteController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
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
        _submitError = 'Unable to add to waitlist. Please try again.';
      });
    }
  }

  List<AppDropdownOption<String>> get _physioDropdownOptions {
    final physios = _options?.physios ?? const <AppointmentPhysioOptionModel>[];
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(
        value: _anyPhysioValue,
        label: 'Any physio',
      ),
      ...physios.map(
        (p) => AppDropdownOption<String>(value: p.id, label: p.name),
      ),
    ];
  }

  List<AppDropdownOption<String>> get _visitTypeDropdownOptions {
    final kinds = _options?.kinds ?? const <AppointmentKindOptionModel>[];
    return kinds
        .map(
          (k) => AppDropdownOption<String>(
            value: k.value,
            label: k.minutes > 0 ? '${k.label} (${k.minutes} min)' : k.label,
          ),
        )
        .toList();
  }

  List<AppDropdownOption<String>> get _branchDropdownOptions {
    final branches =
        _options?.branches ?? const <AppointmentBranchOptionModel>[];
    return branches
        .map((b) => AppDropdownOption<String>(value: b.id, label: b.name))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final patientPickerOptions = _patients
        .map(
          (p) => AppPickerOption<String>(
            value: p.id,
            label: p.fullName.isNotEmpty ? p.fullName : p.patientCode,
            subtitle: <String>[
              if (p.patientCode.isNotEmpty) p.patientCode,
              if (p.phone.isNotEmpty) p.phone,
            ].join(' · '),
          ),
        )
        .toList();

    final branchOptions = _branchDropdownOptions;

    return PopScope(
      canPop: !_isSubmitting,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AnimatedSize(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: _submitError != null && _submitError!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                    child: AppBanner(
                      title: _submitError!,
                      tone: StatusTone.danger,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const _MicroHeading('PATIENT'),
          const AppGap.s8(),
          if (_isLoadingPatients)
            const SkeletonBox(width: double.infinity, height: 48)
          else if (_patientsError != null)
            AppBanner(
              title: _patientsError!,
              tone: StatusTone.danger,
              actionLabel: 'Retry',
              onAction: _loadPatients,
            )
          else
            AppSelectSheetField<String>(
              options: patientPickerOptions,
              value: _selectedPatientId,
              enabled: !_isSubmitting,
              sheetTitle: 'Select patient',
              hintText: 'Select patient',
              searchHint: 'Search name, ID or phone',
              emptySearchMessage: 'No matching patients',
              errorText: _patientValidationError,
              leadingIcon: const Icon(
                Icons.person_outline_rounded,
                size: AppSpacing.iconMd,
              ),
              onChanged: (value) {
                setState(() {
                  _selectedPatientId = value;
                  _patientValidationError = null;
                });
              },
            ),
          const AppGap.s20(),
          const _MicroHeading('PREFERENCES'),
          const AppGap.s8(),
          if (_isLoadingOptions)
            const Column(
              children: <Widget>[
                SkeletonBox(width: double.infinity, height: 48),
                AppGap.s12(),
                SkeletonBox(width: double.infinity, height: 48),
              ],
            )
          else if (_optionsError != null)
            AppBanner(
              title: _optionsError!,
              tone: StatusTone.danger,
              actionLabel: 'Retry',
              onAction: _loadAppointmentOptions,
            )
          else ...<Widget>[
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final physioField = AppDropdownField<String>(
                  label: 'Physiotherapist',
                  value: _selectedPhysioId,
                  enabled: !_isSubmitting,
                  options: _physioDropdownOptions,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedPhysioId = value);
                    }
                  },
                );
                final visitTypeField = AppDropdownField<String>(
                  label: 'Visit type',
                  value: _selectedKind,
                  errorText: _kindValidationError,
                  enabled: !_isSubmitting,
                  options: _visitTypeDropdownOptions,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedKind = value;
                        _kindValidationError = null;
                      });
                    }
                  },
                );

                if (constraints.maxWidth < 330 || textScale > 1.15) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      physioField,
                      const AppGap.s12(),
                      visitTypeField,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: physioField),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(child: visitTypeField),
                  ],
                );
              },
            ),
            if (branchOptions.isNotEmpty) ...<Widget>[
              const AppGap.s12(),
              AppDropdownField<String>(
                label: 'Branch',
                value: _selectedBranchId,
                enabled: !_isSubmitting,
                options: branchOptions,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedBranchId = value);
                  }
                },
              ),
            ],
          ],
          const AppGap.s12(),
          AppDropdownField<String>(
            label: 'Time of day',
            value: _selectedWhen,
            enabled: !_isSubmitting,
            options: _timeOfDayOptions,
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedWhen = value);
              }
            },
          ),
          const AppGap.s20(),
          const _MicroHeading('PREFERRED DAYS  (NONE = ANY)'),
          const AppGap.s8(),
          AppChipGroup<int>.multi(
            selectedValues: _selectedWeekdays,
            onChanged: _isSubmitting
                ? (_) {}
                : (values) => setState(() => _selectedWeekdays = values),
            options: _weekdayOptions,
          ),
          const AppGap.s20(),
          const _MicroHeading('DATE WINDOW'),
          const AppGap.s8(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final notBeforeField = AppDateFieldShell(
                label: 'Not before',
                hintText: 'Select date',
                valueText: _formatDate(_notBefore),
                enabled: !_isSubmitting,
                onTap: () => _pickDate(isStart: true),
                onClear: _notBefore != null && !_isSubmitting
                    ? () => setState(() => _notBefore = null)
                    : null,
                clearTooltip: 'Clear date',
              );
              final notAfterField = AppDateFieldShell(
                label: 'Not after (optional)',
                hintText: 'Select date',
                valueText: _formatDate(_notAfter),
                enabled: !_isSubmitting,
                onTap: () => _pickDate(isStart: false),
                onClear: _notAfter != null && !_isSubmitting
                    ? () => setState(() => _notAfter = null)
                    : null,
                clearTooltip: 'Clear date',
              );

              if (constraints.maxWidth < 330 || textScale > 1.15) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    notBeforeField,
                    const AppGap.s12(),
                    notAfterField,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: notBeforeField),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: notAfterField),
                ],
              );
            },
          ),
          const AppGap.s16(),
          AppMultilineField(
            controller: _noteController,
            label: 'Note (optional)',
            hintText: 'Any scheduling preferences or notes...',
            enabled: !_isSubmitting,
            maxLength: 255,
            minLines: 2,
            maxLines: 4,
          ),
          const AppGap.s20(),
          Divider(height: 1, thickness: 1, color: colors.border),
          const AppGap.s16(),
          LayoutBuilder(
            builder: (context, constraints) {
              final cancelButton = AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
              );
              final saveButton = AppButton(
                label: 'Save',
                isFullWidth: true,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _handleSave,
              );

              if (constraints.maxWidth < 250) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    saveButton,
                    const AppGap.s8(),
                    cancelButton,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: cancelButton),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: saveButton),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MicroHeading extends StatelessWidget {
  const _MicroHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Text(
      text,
      style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
        color: colors.textSubtle,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
    );
  }
}
