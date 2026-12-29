import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../waitlist/data/appointment_options_model.dart';
import '../data/class_session_model.dart';
import '../data/classes_api_service.dart';

class NewClassSheet extends StatefulWidget {
  const NewClassSheet({this.apiService, this.initialClass, super.key});

  final ClassesApiService? apiService;
  final ClassSessionModel? initialClass;

  static Future<List<ClassSessionModel>?> show(
    BuildContext context, {
    ClassesApiService? apiService,
  }) {
    return AppBottomSheet.show<List<ClassSessionModel>>(
      context,
      title: 'New class',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => NewClassSheet(apiService: apiService),
    );
  }

  static Future<ClassSessionModel?> showEdit(
    BuildContext context, {
    required ClassSessionModel initialClass,
    ClassesApiService? apiService,
  }) {
    return AppBottomSheet.show<ClassSessionModel>(
      context,
      title: 'Edit class',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) =>
          NewClassSheet(apiService: apiService, initialClass: initialClass),
    );
  }

  @override
  State<NewClassSheet> createState() => _NewClassSheetState();
}

class _NewClassSheetState extends State<NewClassSheet> {
  static const _unassignedPhysioValue = '';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _placesController = TextEditingController(text: '8');
  final _weeksController = TextEditingController(text: '1');
  final _notesController = TextEditingController();

  late final ClassesApiService _api;
  AppointmentOptionsModel? _options;
  bool _isLoadingOptions = true;
  String? _optionsError;

  String _selectedPhysioId = _unassignedPhysioValue;
  String? _selectedBranchId;
  late DateTime _selectedDate;
  TimeOfDay _fromTime = const TimeOfDay(hour: 16, minute: 0);
  TimeOfDay _toTime = const TimeOfDay(hour: 17, minute: 0);

  bool _isSubmitting = false;
  String? _submitError;

  bool get _isEditing => widget.initialClass != null;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ClassesApiService();
    final initial = widget.initialClass;
    if (initial != null) {
      _nameController.text = initial.title;
      _placesController.text = '${initial.capacity > 0 ? initial.capacity : 8}';
      _notesController.text = initial.notes;
      _selectedPhysioId = initial.physio ?? _unassignedPhysioValue;
      _selectedBranchId = initial.branch.isNotEmpty ? initial.branch : null;

      final parsedStart =
          DateTime.tryParse(initial.start)?.toLocal() ??
          DateTime.tryParse(initial.date);
      final now = DateTime.now();
      _selectedDate = parsedStart != null
          ? DateTime(parsedStart.year, parsedStart.month, parsedStart.day)
          : DateTime(now.year, now.month, now.day);

      _fromTime = _parseClockOrFallback(
        initial.time,
        isoFallback: initial.start,
        fallback: _fromTime,
      );
      _toTime = _parseClockOrFallback(
        initial.endTime,
        isoFallback: initial.end,
        fallback: _toTime,
      );
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
    }
    _loadOptions();
  }

  TimeOfDay _parseClockOrFallback(
    String rawClock, {
    required String isoFallback,
    required TimeOfDay fallback,
  }) {
    final parts = rawClock.trim().split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    final parsedIso = DateTime.tryParse(isoFallback)?.toLocal();
    if (parsedIso != null) {
      return TimeOfDay(hour: parsedIso.hour, minute: parsedIso.minute);
    }
    return fallback;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _placesController.dispose();
    _weeksController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    if (mounted) {
      setState(() {
        _isLoadingOptions = true;
        _optionsError = null;
      });
    }

    try {
      final options = await _api.fetchAppointmentOptions();
      if (!mounted) return;
      setState(() {
        _options = options;
        _isLoadingOptions = false;
        _selectedBranchId ??= options.mainBranch?.id;
        final validPhysioIds = options.physios.map((p) => p.id).toSet();
        if (!validPhysioIds.contains(_selectedPhysioId)) {
          _selectedPhysioId = _unassignedPhysioValue;
        }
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
        _optionsError = 'Unable to load options.';
      });
    }
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatIsoDateTime(DateTime date, TimeOfDay time) {
    final local = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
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

  Future<void> _pickDate() async {
    if (_isSubmitting) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime({required bool isStart}) async {
    if (_isSubmitting) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _fromTime : _toTime,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _fromTime = picked;
      } else {
        _toTime = picked;
      }
      _submitError = null;
    });
  }

  String? _validateRange(String? value, {required int min, required int max}) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < min || parsed > max) {
      return '$min–$max';
    }
    return null;
  }

  Future<void> _handleSave() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final startMinutes = _fromTime.hour * 60 + _fromTime.minute;
    final endMinutes = _toTime.hour * 60 + _toTime.minute;
    if (endMinutes <= startMinutes) {
      setState(() => _submitError = 'End time must be after start time.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final physio = _selectedPhysioId == _unassignedPhysioValue
        ? null
        : _selectedPhysioId;
    final startIso = _formatIsoDateTime(_selectedDate, _fromTime);
    final endIso = _formatIsoDateTime(_selectedDate, _toTime);
    final capacity = int.parse(_placesController.text.trim());
    final notes = _notesController.text.trim();

    try {
      if (_isEditing) {
        final updated = await _api.updateClass(
          id: widget.initialClass!.id,
          title: _nameController.text.trim(),
          physio: physio,
          start: startIso,
          end: endIso,
          capacity: capacity,
          notes: notes,
        );
        if (!mounted) return;
        Navigator.of(context).pop(updated);
      } else {
        final created = await _api.createClass(
          title: _nameController.text.trim(),
          branch: _selectedBranchId,
          physio: physio,
          start: startIso,
          end: endIso,
          capacity: capacity,
          weeks: int.parse(_weeksController.text.trim()),
          notes: notes,
        );
        if (!mounted) return;
        Navigator.of(context).pop(created);
      }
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
        _submitError = _isEditing
            ? 'Unable to update class. Please try again.'
            : 'Unable to create class. Please try again.';
      });
    }
  }

  List<AppDropdownOption<String>> get _physioDropdownOptions {
    final physios = _options?.physios ?? const <AppointmentPhysioOptionModel>[];
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(
        value: _unassignedPhysioValue,
        label: 'Unassigned',
      ),
      ...physios.map(
        (p) => AppDropdownOption<String>(value: p.id, label: p.name),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final digitsOnly = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];

    return PopScope(
      canPop: !_isSubmitting,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
            const _MicroHeading('CLASS DETAILS'),
            const AppGap.s8(),
            AppTextField(
              controller: _nameController,
              label: 'Name',
              isRequired: true,
              hintText: 'Back school',
              enabled: !_isSubmitting,
              maxLength: 120,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Class name is required.';
                }
                return null;
              },
            ),
            const AppGap.s12(),
            if (_isLoadingOptions)
              const SkeletonBox(width: double.infinity, height: 48)
            else if (_optionsError != null)
              AppBanner(
                title: _optionsError!,
                tone: StatusTone.danger,
                actionLabel: 'Retry',
                onAction: _loadOptions,
              )
            else
              AppDropdownField<String>(
                label: 'Led by',
                value: _selectedPhysioId,
                enabled: !_isSubmitting,
                options: _physioDropdownOptions,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPhysioId = value);
                  }
                },
              ),
            const AppGap.s20(),
            const _MicroHeading('SCHEDULE'),
            const AppGap.s8(),
            AppDateFieldShell(
              label: 'Date',
              isRequired: true,
              valueText: _formatDate(_selectedDate),
              enabled: !_isSubmitting,
              onTap: _pickDate,
            ),
            const AppGap.s12(),
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final fromField = AppDateFieldShell(
                  label: 'From',
                  leadingIcon: Icons.schedule_rounded,
                  valueText: _fromTime.format(context),
                  enabled: !_isSubmitting,
                  onTap: () => _pickTime(isStart: true),
                );
                final toField = AppDateFieldShell(
                  label: 'To',
                  leadingIcon: Icons.schedule_rounded,
                  valueText: _toTime.format(context),
                  enabled: !_isSubmitting,
                  onTap: () => _pickTime(isStart: false),
                );

                if (constraints.maxWidth < 290 || textScale > 1.2) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[fromField, const AppGap.s12(), toField],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: fromField),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(child: toField),
                  ],
                );
              },
            ),
            const AppGap.s20(),
            _MicroHeading(_isEditing ? 'CAPACITY' : 'CAPACITY & REPEAT'),
            const AppGap.s8(),
            if (_isEditing)
              AppTextField(
                controller: _placesController,
                label: 'Places',
                enabled: !_isSubmitting,
                keyboardType: TextInputType.number,
                inputFormatters: digitsOnly,
                textInputAction: TextInputAction.next,
                validator: (v) => _validateRange(v, min: 1, max: 100),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: _placesController,
                      label: 'Places',
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      textInputAction: TextInputAction.next,
                      validator: (v) => _validateRange(v, min: 1, max: 100),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppTextField(
                      controller: _weeksController,
                      label: 'Weeks',
                      helperText: 'More than 1 repeats weekly (1–26).',
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      textInputAction: TextInputAction.next,
                      validator: (v) => _validateRange(v, min: 1, max: 26),
                    ),
                  ),
                ],
              ),
            const AppGap.s16(),
            AppMultilineField(
              controller: _notesController,
              label: 'Notes (optional)',
              hintText: 'Optional class details...',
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
                  label: _isEditing ? 'Save changes' : 'Save',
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
