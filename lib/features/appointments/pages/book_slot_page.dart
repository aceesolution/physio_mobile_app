import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/appointments_view_models.dart';
import '../data/book_slot_models.dart';
import '../widgets/appointment_time_slot_grid.dart';
import '../widgets/appointments_day_strip.dart';

/// Appointment booking screen allowing staff to select a patient,
/// physiotherapist, dual BS/AD date, and available time slot with a sticky
/// summary bar and confirmation button.
class BookSlotPage extends StatelessWidget {
  /// Creates a [BookSlotPage].
  const BookSlotPage({
    required this.strings,
    required this.patients,
    required this.selectedPatientId,
    required this.onPatientSelected,
    required this.physios,
    required this.selectedPhysioId,
    required this.onPhysioSelected,
    required this.bsMonthYear,
    required this.days,
    required this.selectedDayId,
    required this.onDaySelected,
    required this.timeSlots,
    required this.selectedSlotId,
    required this.onSlotSelected,
    required this.onConfirmBooking,
    this.adMonthYear,
    this.summaryText,
    this.patientSearchController,
    this.onPatientSearchChanged,
    this.onPatientSearchClear,
    this.isLoadingSlots = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.onRetry,
    this.banner,
    super.key,
  });

  /// Localized copy bundle.
  final BookSlotScreenStrings strings;

  /// Matching patient options displayed under the search bar.
  final List<BookSlotPatientOption> patients;

  /// Currently selected patient id.
  final String? selectedPatientId;

  /// Called when the user selects a patient card.
  final ValueChanged<String> onPatientSelected;

  /// Selectable physiotherapists.
  final List<BookSlotPhysioOption> physios;

  /// Currently selected physiotherapist id.
  final String? selectedPhysioId;

  /// Called when the user selects a physiotherapist card.
  final ValueChanged<String> onPhysioSelected;

  /// Primary Bikram Sambat month/year label.
  final String bsMonthYear;

  /// Optional secondary AD month/year label.
  final String? adMonthYear;

  /// Horizontal dual-date day options.
  final List<AppointmentDayOption> days;

  /// Currently selected day id.
  final String selectedDayId;

  /// Called when the user selects a day card.
  final ValueChanged<String> onDaySelected;

  /// Available and unavailable time slots for the selected day/physio.
  final List<BookSlotTimeOption> timeSlots;

  /// Currently selected slot id.
  final String? selectedSlotId;

  /// Called when an available time slot is tapped.
  final ValueChanged<String> onSlotSelected;

  /// Called when Confirm Booking is pressed.
  final VoidCallback? onConfirmBooking;

  /// Pre-formatted summary displayed above Confirm Booking.
  final String? summaryText;

  /// Optional search controller for the patient search bar.
  final TextEditingController? patientSearchController;

  /// Debounced patient search callback.
  final ValueChanged<String>? onPatientSearchChanged;

  /// Clear patient search callback.
  final VoidCallback? onPatientSearchClear;

  /// Shows time-slot loading skeletons when true.
  final bool isLoadingSlots;

  /// Displays a blocking spinner and disables actions when true.
  final bool isSubmitting;

  /// Non-null message displays [ErrorView] in the time-slot section.
  final String? errorMessage;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  /// Optional inline banner rendered directly below the app bar.
  final Widget? banner;

  bool get _canConfirm =>
      !isSubmitting &&
      !isLoadingSlots &&
      selectedPatientId != null &&
      selectedPhysioId != null &&
      selectedSlotId != null &&
      onConfirmBooking != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppBlockingOverlay(
      isLoading: isSubmitting,
      message: strings.bookingMessage,
      child: AppScaffold(
        usePagePadding: false,
        banner: banner,
        appBar: AppAppBar(
          title: strings.pageTitle,
          subtitle: strings.pageSubtitle,
          toolbarHeight: 60,
        ),
        bottomActionBar: AppBottomActionBar(
          primaryLabel: strings.confirmBookingLabel,
          isPrimaryLoading: isSubmitting,
          isPrimaryEnabled: _canConfirm,
          onPrimary: _canConfirm ? onConfirmBooking : null,
          respectKeyboardInsets: false,
          header: summaryText != null && summaryText!.isNotEmpty
              ? Text(
                  summaryText!,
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
          padding: const EdgeInsets.only(
            top: AppSpacing.s16,
            bottom: AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionHeader(title: strings.patientSectionTitle),
                    const SizedBox(height: AppSpacing.s8),
                    AppSearchField(
                      controller: patientSearchController,
                      hintText: strings.patientSearchHint,
                      clearTooltip: strings.clearSearchTooltip,
                      enabled: !isSubmitting,
                      onChanged: onPatientSearchChanged,
                      onClear: onPatientSearchClear,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    if (patients.isEmpty)
                      EmptyState(
                        icon: Icons.person_search_outlined,
                        title: strings.emptyPatientsTitle,
                      )
                    else
                      ...List<Widget>.generate(patients.length, (index) {
                        final patient = patients[index];
                        final isSelected = patient.id == selectedPatientId;
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < patients.length - 1
                                ? AppSpacing.s8
                                : 0,
                          ),
                          child: AppListTile(
                            title: patient.name,
                            subtitle: patient.subtitle,
                            selected: isSelected,
                            enabled: !isSubmitting,
                            leading: AppAvatar(
                              name: patient.name,
                              imageUrl: patient.imageUrl,
                              tone: patient.avatarTone,
                              size: AppAvatarSize.md,
                            ),
                            trailing: Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              size: AppSpacing.iconMd,
                              color: isSelected
                                  ? colors.brandPrimary
                                  : colors.inputBorder,
                            ),
                            onTap: () => onPatientSelected(patient.id),
                          ),
                        );
                      }),
                    const SizedBox(height: AppSpacing.s20),
                    SectionHeader(title: strings.physioSectionTitle),
                    const SizedBox(height: AppSpacing.s8),
                    ...List<Widget>.generate(physios.length, (index) {
                      final physio = physios[index];
                      final isSelected = physio.id == selectedPhysioId;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index < physios.length - 1
                              ? AppSpacing.s8
                              : 0,
                        ),
                        child: AppListTile(
                          title: physio.name,
                          subtitle: physio.subtitle,
                          selected: isSelected,
                          enabled: !isSubmitting && physio.enabled,
                          leading: AppAvatar(
                            name: physio.name,
                            imageUrl: physio.imageUrl,
                            tone: physio.avatarTone,
                            size: AppAvatarSize.md,
                          ),
                          trailing: Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: AppSpacing.iconMd,
                            color: isSelected
                                ? colors.brandPrimary
                                : colors.inputBorder,
                          ),
                          onTap: () => onPhysioSelected(physio.id),
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.s20),
                    SectionHeader(
                      title: strings.dateSectionTitle,
                      trailing: DualDateText(
                        bsDate: bsMonthYear,
                        adDate: adMonthYear,
                        layout: DualDateLayout.inline,
                      ),
                    ),
                  ],
                ),
              ),
              if (days.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s12),
                AppointmentsDayStrip(
                  days: days,
                  selectedDayId: selectedDayId,
                  onDaySelected: onDaySelected,
                ),
              ],
              const SizedBox(height: AppSpacing.s20),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageMargin,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SectionHeader(title: strings.timeSectionTitle),
                    const SizedBox(height: AppSpacing.s12),
                    if (isLoadingSlots)
                      const _TimeSlotsSkeleton()
                    else if (errorMessage != null)
                      ErrorView(
                        title: strings.errorTitle,
                        message: errorMessage,
                        retryLabel: strings.errorRetryLabel,
                        onRetry: onRetry,
                      )
                    else if (timeSlots.isEmpty)
                      EmptyState(
                        icon: Icons.schedule_outlined,
                        title: strings.emptySlotsTitle,
                        message: strings.emptySlotsMessage,
                      )
                    else
                      AppointmentTimeSlotGrid(
                        slots: timeSlots,
                        selectedSlotId: selectedSlotId,
                        enabled: !isSubmitting,
                        onSlotSelected: onSlotSelected,
                      ),
                  ],
                ),
              ),
            ],
          ),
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
