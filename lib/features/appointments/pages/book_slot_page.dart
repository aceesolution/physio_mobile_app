import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/book_slot_models.dart';
import '../widgets/appointment_time_slot_grid.dart';

/// Appointment booking screen allowing staff to select a patient,
/// physiotherapist, date (text field with calendar picker), time slot,
/// optional course of visits (`daily`, `alternate`, `weekdays` per
/// `POST /api/v1/appointments/series`), and notes.
class BookSlotPage extends StatefulWidget {
  const BookSlotPage({
    required this.strings,
    required this.patients,
    required this.selectedPatientId,
    required this.onPatientSelected,
    required this.physios,
    required this.selectedPhysioId,
    required this.onPhysioSelected,
    required this.selectedDate,
    required this.onDateSelected,
    this.kindOptions = const <AppDropdownOption<String>>[],
    this.selectedKind,
    this.onKindSelected,
    required this.timeSlots,
    required this.selectedSlotId,
    required this.onSlotSelected,
    required this.onConfirmBooking,
    this.summaryText,
    this.dateSecondaryText,
    this.patientSearchController,
    this.onPatientSearchChanged,
    this.onPatientSearchClear,
    this.selectedCoursePattern = 'single',
    this.onCoursePatternSelected,
    this.courseCount = 1,
    this.onCourseCountChanged,
    this.selectedCourseWeekdays = const <int>[],
    this.onCourseWeekdaysChanged,
    this.noteController,
    this.onNoteChanged,
    this.isLoadingSlots = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.onRetry,
    this.banner,
    super.key,
  });

  final BookSlotScreenStrings strings;
  final List<BookSlotPatientOption> patients;
  final String? selectedPatientId;
  final ValueChanged<String> onPatientSelected;
  final List<BookSlotPhysioOption> physios;
  final String? selectedPhysioId;
  final ValueChanged<String> onPhysioSelected;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final List<AppDropdownOption<String>> kindOptions;
  final String? selectedKind;
  final ValueChanged<String>? onKindSelected;
  final String? dateSecondaryText;
  final List<BookSlotTimeOption> timeSlots;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotSelected;
  final VoidCallback? onConfirmBooking;
  final String? summaryText;
  final TextEditingController? patientSearchController;
  final ValueChanged<String>? onPatientSearchChanged;
  final VoidCallback? onPatientSearchClear;

  /// `'single'` (POST /appointments), or `'daily'` / `'alternate'` / `'weekdays'`
  /// matching `PatternEnum` on `POST /api/v1/appointments/series`.
  final String selectedCoursePattern;
  final ValueChanged<String>? onCoursePatternSelected;

  /// Number of visits (1–60) when booking a course of visits.
  final int courseCount;
  final ValueChanged<int>? onCourseCountChanged;

  /// Python weekday indices (`Mon=0 .. Sun=6`) for `pattern: 'weekdays'`.
  final List<int> selectedCourseWeekdays;
  final ValueChanged<List<int>>? onCourseWeekdaysChanged;

  final TextEditingController? noteController;
  final ValueChanged<String>? onNoteChanged;
  final bool isLoadingSlots;
  final bool isSubmitting;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Widget? banner;

  @override
  State<BookSlotPage> createState() => _BookSlotPageState();
}

class _BookSlotPageState extends State<BookSlotPage> {
  static const _weekdayOptions = <({int index, String label})>[
    (index: 0, label: 'Mon'),
    (index: 1, label: 'Tue'),
    (index: 2, label: 'Wed'),
    (index: 3, label: 'Thu'),
    (index: 4, label: 'Fri'),
    (index: 5, label: 'Sat'),
    (index: 6, label: 'Sun'),
  ];

  late final TextEditingController _countController;

  @override
  void initState() {
    super.initState();
    _countController = TextEditingController(
      text: widget.courseCount >= 1 ? '${widget.courseCount}' : '1',
    );
  }

  @override
  void didUpdateWidget(covariant BookSlotPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.courseCount != widget.courseCount) {
      final nextText = '${widget.courseCount}';
      if (_countController.text != nextText) {
        _countController.text = nextText;
      }
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  bool get _isSeries => widget.selectedCoursePattern != 'single';

  bool get _hasValidCourse {
    if (!_isSeries) return true;
    final count = int.tryParse(_countController.text.trim()) ?? 0;
    if (count < 1 || count > 60) return false;
    if (widget.selectedCoursePattern == 'weekdays' &&
        widget.selectedCourseWeekdays.isEmpty) {
      return false;
    }
    return true;
  }

  bool get _canConfirm =>
      !widget.isSubmitting &&
      !widget.isLoadingSlots &&
      widget.selectedPatientId != null &&
      widget.selectedPhysioId != null &&
      widget.selectedSlotId != null &&
      _hasValidCourse &&
      widget.onConfirmBooking != null;

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate() async {
    if (widget.isSubmitting) return;
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = widget.selectedDate.isBefore(today)
        ? today
        : widget.selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
      helpText: widget.strings.dateFieldLabel,
    );
    if (!mounted || picked == null) return;
    widget.onDateSelected(DateTime(picked.year, picked.month, picked.day));
  }

  void _toggleWeekday(int dayIndex) {
    if (widget.isSubmitting || widget.onCourseWeekdaysChanged == null) return;
    final next = List<int>.from(widget.selectedCourseWeekdays);
    if (next.contains(dayIndex)) {
      next.remove(dayIndex);
    } else {
      next.add(dayIndex);
      next.sort();
    }
    widget.onCourseWeekdaysChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = widget.strings;
    final enabled = !widget.isSubmitting;

    final courseOptions = <AppDropdownOption<String>>[
      AppDropdownOption<String>(value: 'single', label: s.courseSingleLabel),
      AppDropdownOption<String>(value: 'daily', label: s.courseDailyLabel),
      AppDropdownOption<String>(
        value: 'alternate',
        label: s.courseAlternateLabel,
      ),
      AppDropdownOption<String>(
        value: 'weekdays',
        label: s.courseWeekdaysLabel,
      ),
    ];

    return AppBlockingOverlay(
      isLoading: widget.isSubmitting,
      message: s.bookingMessage,
      child: AppScaffold(
        usePagePadding: false,
        banner: widget.banner,
        appBar: AppAppBar(title: s.pageTitle),
        bottomActionBar: AppBottomActionBar(
          primaryLabel: s.confirmBookingLabel,
          isPrimaryLoading: widget.isSubmitting,
          isPrimaryEnabled: _canConfirm,
          onPrimary: _canConfirm ? widget.onConfirmBooking : null,
          respectKeyboardInsets: false,
          header: widget.summaryText != null && widget.summaryText!.isNotEmpty
              ? Text(
                  widget.summaryText!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.tabular(
                    (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : null,
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _BookingSectionCard(
                icon: Icons.badge_outlined,
                title: '${s.patientSectionTitle} & ${s.physioSectionTitle}',
                children: <Widget>[
                  AppSelectSheetField<String>(
                    label: s.patientSectionTitle,
                    isRequired: true,
                    enabled: enabled,
                    value: widget.selectedPatientId,
                    hintText: s.patientSearchHint,
                    sheetTitle: 'Select ${s.patientSectionTitle.toLowerCase()}',
                    searchHint: s.patientSearchHint,
                    emptySearchMessage: s.emptyPatientsTitle,
                    leadingIcon: Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    options: widget.patients
                        .map(
                          (patient) => AppPickerOption<String>(
                            value: patient.id,
                            label: patient.name,
                            subtitle: patient.subtitle,
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onPatientSelected(value);
                      }
                    },
                  ),
                  const AppGap.s16(),
                  AppSelectSheetField<String>(
                    label: s.physioSectionTitle,
                    isRequired: true,
                    enabled: enabled,
                    value: widget.selectedPhysioId,
                    hintText: 'Select ${s.physioSectionTitle.toLowerCase()}',
                    sheetTitle: 'Select ${s.physioSectionTitle.toLowerCase()}',
                    searchHint:
                        'Search ${s.physioSectionTitle.toLowerCase()}...',
                    emptySearchMessage: 'No physiotherapists available',
                    leadingIcon: Icon(
                      Icons.medical_services_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    options: widget.physios
                        .map(
                          (physio) => AppPickerOption<String>(
                            value: physio.id,
                            label: physio.name,
                            subtitle: physio.subtitle,
                            enabled: physio.enabled,
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        widget.onPhysioSelected(value);
                      }
                    },
                  ),
                ],
              ),
              const AppGap.s16(),
              _BookingSectionCard(
                icon: Icons.calendar_today_outlined,
                title: '${s.dateSectionTitle} & ${s.timeSectionTitle}',
                children: <Widget>[
                  AppDateFieldShell(
                    label: s.dateFieldLabel,
                    isRequired: true,
                    enabled: enabled,
                    valueText: _formatDate(widget.selectedDate),
                    secondaryText: widget.dateSecondaryText,
                    hintText: s.dateFieldHint,
                    leadingIcon: Icons.calendar_month_outlined,
                    onTap: _pickDate,
                  ),
                  if (widget.kindOptions.isNotEmpty) ...<Widget>[
                    const AppGap.s16(),
                    AppDropdownField<String>(
                      label: 'Appointment type',
                      enabled: enabled && widget.onKindSelected != null,
                      value: widget.selectedKind,
                      options: widget.kindOptions,
                      onChanged: (value) {
                        if (value != null && widget.onKindSelected != null) {
                          widget.onKindSelected!(value);
                        }
                      },
                    ),
                  ],
                  const AppGap.s16(),
                  const AppDivider(),
                  const AppGap.s16(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: Text(
                      s.timeSectionTitle.toUpperCase(),
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textSubtle,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.7,
                          ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: widget.isLoadingSlots
                        ? const KeyedSubtree(
                            key: ValueKey<String>('loading'),
                            child: _TimeSlotsSkeleton(),
                          )
                        : widget.errorMessage != null
                        ? KeyedSubtree(
                            key: const ValueKey<String>('error'),
                            child: ErrorView(
                              title: s.errorTitle,
                              message: widget.errorMessage,
                              retryLabel: s.errorRetryLabel,
                              onRetry: widget.onRetry,
                            ),
                          )
                        : widget.timeSlots.isEmpty
                        ? KeyedSubtree(
                            key: const ValueKey<String>('empty'),
                            child: EmptyState(
                              icon: Icons.schedule_outlined,
                              title: s.emptySlotsTitle,
                              message: s.emptySlotsMessage,
                            ),
                          )
                        : KeyedSubtree(
                            key: const ValueKey<String>('grid'),
                            child: AppointmentTimeSlotGrid(
                              slots: widget.timeSlots,
                              selectedSlotId: widget.selectedSlotId,
                              enabled: enabled,
                              onSlotSelected: widget.onSlotSelected,
                            ),
                          ),
                  ),
                ],
              ),
              const AppGap.s16(),
              _BookingSectionCard(
                icon: Icons.repeat_rounded,
                title: s.courseSectionTitle,
                children: <Widget>[
                  AppDropdownField<String>(
                    label: s.coursePatternLabel,
                    enabled: enabled && widget.onCoursePatternSelected != null,
                    value: widget.selectedCoursePattern,
                    options: courseOptions,
                    onChanged: (value) {
                      if (value != null &&
                          widget.onCoursePatternSelected != null) {
                        widget.onCoursePatternSelected!(value);
                      }
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: _isSeries
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                AppTextField(
                                  controller: _countController,
                                  label: s.courseCountLabel,
                                  helperText: s.courseCountHelper,
                                  isRequired: true,
                                  enabled: enabled,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: <TextInputFormatter>[
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(2),
                                  ],
                                  onChanged: (value) {
                                    final parsed = int.tryParse(value.trim());
                                    if (parsed != null &&
                                        widget.onCourseCountChanged != null) {
                                      widget.onCourseCountChanged!(parsed);
                                    }
                                    setState(() {});
                                  },
                                ),
                                if (widget.selectedCoursePattern ==
                                    'weekdays') ...<Widget>[
                                  const AppGap.s16(),
                                  Text(
                                    s.courseWeekdaysLabelTitle.toUpperCase(),
                                    style:
                                        (textTheme.labelSmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textSubtle,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.7,
                                            ),
                                  ),
                                  const AppGap.s8(),
                                  Wrap(
                                    spacing: AppSpacing.s8,
                                    runSpacing: AppSpacing.s8,
                                    children: _weekdayOptions.map((day) {
                                      final selected = widget
                                          .selectedCourseWeekdays
                                          .contains(day.index);
                                      return FilterChip(
                                        label: Text(day.label),
                                        selected: selected,
                                        showCheckmark: false,
                                        selectedColor: colors.brandSelectedTint,
                                        backgroundColor: colors.surface,
                                        side: BorderSide(
                                          color: selected
                                              ? colors.brandPrimary
                                              : colors.border,
                                        ),
                                        labelStyle:
                                            (textTheme.bodySmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: selected
                                                      ? colors.brandPrimary
                                                      : colors.textSecondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                        onSelected: enabled
                                            ? (_) => _toggleWeekday(day.index)
                                            : null,
                                      );
                                    }).toList(),
                                  ),
                                  if (widget
                                      .selectedCourseWeekdays
                                      .isEmpty) ...<Widget>[
                                    const AppGap.s4(),
                                    Text(
                                      'Select at least one day.',
                                      style:
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.danger.text,
                                              ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              const AppGap.s16(),
              _BookingSectionCard(
                icon: Icons.notes_rounded,
                title: s.noteLabel,
                children: <Widget>[
                  AppMultilineField(
                    controller: widget.noteController,
                    hintText: s.noteHint,
                    enabled: enabled,
                    maxLength: 255,
                    minLines: 2,
                    maxLines: 4,
                    onChanged: widget.onNoteChanged,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingSectionCard extends StatelessWidget {
  const _BookingSectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      header: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      ),
    );
  }
}

class _TimeSlotsSkeleton extends StatelessWidget {
  const _TimeSlotsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: SkeletonBox(height: 48)),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: SkeletonBox(height: 48)),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: SkeletonBox(height: 48)),
          ],
        ),
        SizedBox(height: AppSpacing.s8),
        Row(
          children: <Widget>[
            Expanded(child: SkeletonBox(height: 48)),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: SkeletonBox(height: 48)),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: SkeletonBox(height: 48)),
          ],
        ),
      ],
    );
  }
}
