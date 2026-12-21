import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/appointments_view_models.dart';
import '../../features/appointments/data/book_slot_models.dart';
import '../../features/appointments/pages/appointments_page.dart';
import '../../features/more/pages/more_page.dart';
import '../../features/patients/data/patient_details_models.dart';
import '../../features/patients/data/patients_view_models.dart';
import '../../features/patients/pages/patient_details_page.dart';
import '../../features/patients/pages/patients_page.dart';
import '../../features/today/data/today_view_models.dart';
import '../../features/today/pages/today_page.dart';
import '../theme/theme.dart';
import 'nav_bar_preview_data.dart';
import 'quick_action_preview_flows.dart';
import 'quick_actions_sheet.dart';

/// Main bottom-navigation host switching between the four primary clinic tabs
/// and hosting the centered quick-action button.
class NavBarHost extends StatefulWidget {
  /// Creates a [NavBarHost].
  const NavBarHost({super.key});

  @override
  State<NavBarHost> createState() => _NavBarHostState();
}

class _NavBarHostState extends State<NavBarHost> {
  int _currentIndex = 0;
  bool _isEnglish = true;
  String _selectedFilterId = 'all';
  String _searchQuery = '';
  String _selectedPatientFilterId = 'all';
  String _patientSearchQuery = '';
  String _selectedDayId = '2026-11-06';
  String _selectedPhysioId = 'all';
  String _selectedAppointmentFilterId = 'all';

  List<TodayDoctorQueueGroup> get _filteredGroups {
    final query = _searchQuery.trim().toLowerCase();
    return NavBarPreviewData.todayGroups
        .map((group) {
          final matchingItems = group.items.where((item) {
            final matchesFilter = switch (_selectedFilterId) {
              'in_session' => item.statusTone == StatusTone.info,
              'checked_in' => item.statusTone == StatusTone.warning,
              'upcoming' => item.statusTone == StatusTone.neutral,
              _ => true,
            };
            if (!matchesFilter) return false;
            if (query.isEmpty) return true;
            return item.patientName.toLowerCase().contains(query) ||
                item.patientCode.toLowerCase().contains(query) ||
                item.conditionLabel.toLowerCase().contains(query);
          }).toList();
          return TodayDoctorQueueGroup(
            id: group.id,
            headerLabel: group.headerLabel,
            items: matchingItems,
          );
        })
        .where((g) => g.items.isNotEmpty)
        .toList();
  }

  List<PatientListItem> get _filteredPatients {
    final query = _patientSearchQuery.trim().toLowerCase();
    return NavBarPreviewData.patients.where((patient) {
      final matchesFilter = switch (_selectedPatientFilterId) {
        'active' => patient.statusTone == StatusTone.info,
        'new' => patient.statusTone == StatusTone.success,
        'discharged' => patient.statusTone == StatusTone.neutral,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return patient.name.toLowerCase().contains(query) ||
          patient.patientCode.toLowerCase().contains(query) ||
          patient.conditionLabel.toLowerCase().contains(query);
    }).toList();
  }

  List<AppointmentListItem> get _filteredAppointments {
    return NavBarPreviewData.appointments.where((item) {
      return switch (_selectedAppointmentFilterId) {
        'booked' => item.statusTone == StatusTone.neutral,
        'checked_in' => item.statusTone == StatusTone.success,
        'in_session' => item.statusTone == StatusTone.info,
        _ => true,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final navItems = NavBarPreviewData.navItems;
    final tabPages = <Widget>[
      TodayPage(
        strings: NavBarPreviewData.todayStrings,
        bsDate: '२० कार्तिक २०८३',
        adDate: '6 Nov 2026',
        branchName: 'Kathmandu Central',
        userName: 'Sita Rai',
        hasUnreadNotifications: true,
        isPrimaryLanguageSelected: _isEnglish,
        onLanguageChanged: (isPrimary) =>
            setState(() => _isEnglish = isPrimary),
        kpiSummary: NavBarPreviewData.todayKpi,
        filterOptions: NavBarPreviewData.todayFilters,
        selectedFilterId: _selectedFilterId,
        onFilterChanged: (id) => setState(() => _selectedFilterId = id),
        groups: _filteredGroups,
        onSearchChanged: (q) => setState(() => _searchQuery = q),
        onSearchSubmitted: (q) => setState(() => _searchQuery = q),
        onClearSearch: () => setState(() => _searchQuery = ''),
        onEmptyAction: () => setState(() {
          _selectedFilterId = 'all';
          _searchQuery = '';
        }),
        onRefresh: () async {},
      ),
      PatientsPage(
        strings: NavBarPreviewData.patientsStrings,
        branchName: 'Kathmandu Central',
        userName: 'Sita Rai',
        hasUnreadNotifications: true,
        filterOptions: NavBarPreviewData.patientFilters,
        selectedFilterId: _selectedPatientFilterId,
        onFilterChanged: (id) => setState(() => _selectedPatientFilterId = id),
        patients: _filteredPatients,
        onPatientTap: (patient) => _openPatientDetails(context, patient),
        onSearchChanged: (q) => setState(() => _patientSearchQuery = q),
        onSearchSubmitted: (q) => setState(() => _patientSearchQuery = q),
        onClearSearch: () => setState(() => _patientSearchQuery = ''),
        onEmptyAction: () => setState(() {
          _selectedPatientFilterId = 'all';
          _patientSearchQuery = '';
        }),
        onRefresh: () async {},
      ),
      AppointmentsPage(
        strings: NavBarPreviewData.appointmentsStrings,
        branchName: 'Kathmandu Central',
        userName: 'Sita Rai',
        hasUnreadNotifications: true,
        bsMonthYear: 'कार्तिक २०८३',
        adMonthYear: 'Nov 2026',
        days: NavBarPreviewData.appointmentDays,
        selectedDayId: _selectedDayId,
        onDaySelected: (id) => setState(() => _selectedDayId = id),
        physioOptions: NavBarPreviewData.physioOptions,
        selectedPhysioId: _selectedPhysioId,
        onPhysioChanged: (id) =>
            setState(() => _selectedPhysioId = id ?? 'all'),
        filterOptions: NavBarPreviewData.appointmentFilters,
        selectedFilterId: _selectedAppointmentFilterId,
        onFilterChanged: (id) =>
            setState(() => _selectedAppointmentFilterId = id),
        appointments: _filteredAppointments,
        onEmptyAction: () => setState(() {
          _selectedAppointmentFilterId = 'all';
          _selectedPhysioId = 'all';
        }),
        onRefresh: () async {},
      ),
      MorePage(
        strings: NavBarPreviewData.moreStrings,
        branchName: 'Kathmandu Central',
        userName: 'Sita Rai',
        hasUnreadNotifications: true,
        groups: NavBarPreviewData.moreGroups,
        onItemTap: (item) {
          AppSnackbar.info(context, message: item.label);
        },
        onRefresh: () async {},
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: tabPages),
      bottomNavigationBar: AppBottomNavBar(
        items: navItems,
        currentIndex: _currentIndex,
        showActiveIndicator: false,
        onTap: (index) => setState(() => _currentIndex = index),
        centerAction: AppBottomNavCenterAction(
          semanticLabel: 'Quick Actions',
          tooltip: 'Quick Actions',
          onTap: () => _openQuickActions(context),
        ),
      ),
    );
  }

  Future<void> _openQuickActions(BuildContext context) async {
    final selectedId = await QuickActionsSheet.show(
      context,
      title: 'Quick Actions',
      closeTooltip: 'Close',
      emptyTitle: 'No actions available',
      actions: NavBarPreviewData.quickActions,
    );
    if (!context.mounted || selectedId == null) return;
    switch (selectedId) {
      case 'new_patient':
        await QuickActionPreviewFlows.openNewPatient(context);
      case 'book_slot':
        await QuickActionPreviewFlows.openBookSlot(context);
      default:
        final selected = NavBarPreviewData.quickActions.firstWhere(
          (item) => item.id == selectedId,
        );
        AppSnackbar.info(context, message: selected.title);
    }
  }

  void _openPatientDetails(BuildContext context, PatientListItem patient) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => PatientDetailsPage(
          strings: const PatientDetailsScreenStrings(
            pageTitle: 'Patient',
            callLabel: 'Call',
            tabOverview: 'Overview',
            tabSessions: 'Sessions',
            tabAssessments: 'Assessments',
            tabBilling: 'Billing',
            todayVisitTitle: "Today's visit",
            bookNextSessionLabel: 'Book Next Session',
            emptyTabTitle: 'No records yet',
            emptyTabMessage: 'Entries for this tab will appear here.',
            errorTitle: 'Could not load patient',
            errorRetryLabel: 'Retry',
            moreTooltip: 'More options',
          ),
          profile: PatientDetailsProfile(
            id: patient.id,
            name: patient.name,
            patientCode: patient.patientCode,
            ageGenderLabel: patient.ageGenderLabel,
            statusLabel: patient.statusLabel,
            statusTone: patient.statusTone,
            statusIcon: patient.statusIcon,
            avatarTone: patient.avatarTone,
            imageUrl: patient.imageUrl,
          ),
          rehabPlan: PatientRehabPlan(
            statusLabel: 'Rehab Plan Active',
            conditionLabel: patient.conditionLabel,
            sessionProgressLabel: patient.progressLabel,
            progressValue: patient.progressValue,
            clinicianLabel: 'Dr. Anish Joshi, PT',
          ),
          todayVisit: const PatientTodayVisit(
            timeLabel: '09:00 AM',
            statusLabel: 'In Session',
            statusTone: StatusTone.info,
            statusIcon: Icons.person_outline_rounded,
            secondaryActionLabel: 'View Note',
            primaryActionLabel: 'Bill Rs. 800',
          ),
          onMoreTap: () {},
          onCall: () => AppSnackbar.info(
            routeContext,
            message: 'Calling ${patient.name}',
          ),
          onVisitSecondaryAction: () =>
              AppSnackbar.info(routeContext, message: 'View Note'),
          onVisitPrimaryAction: () =>
              AppSnackbar.info(routeContext, message: 'Bill Rs. 800'),
          onBookNextSession: () => QuickActionPreviewFlows.openBookSlot(
            routeContext,
            preselectedPatient: BookSlotPatientOption(
              id: patient.id,
              name: patient.name,
              subtitle: '${patient.patientCode} · ${patient.ageGenderLabel}',
              avatarTone: patient.avatarTone,
            ),
          ),
        ),
      ),
    );
  }
}
