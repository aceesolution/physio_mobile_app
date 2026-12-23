import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/appointments_view_models.dart';
import '../../features/appointments/data/book_slot_models.dart';
import '../../features/appointments/pages/appointments_page.dart';
import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/dashboard/widgets/dashboard_summary_card.dart';
import '../../features/more/pages/more_page.dart';
import '../../features/patients/data/patient_details_models.dart';
import '../../features/patients/data/patients_view_models.dart';
import '../../features/patients/pages/patient_details_page.dart';
import '../../features/patients/pages/patients_page.dart';
import '../../features/today/widgets/today_tab.dart';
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
  String _selectedPatientFilterId = 'all';
  String _patientSearchQuery = '';
  String _selectedDayId = '2026-11-06';
  String _selectedPhysioId = 'all';
  String _selectedAppointmentFilterId = 'all';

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
      const TodayTab(),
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
          if (item.id == 'dashboard') {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (routeContext) => DashboardPage(
                  greetingText: 'Good morning',
                  headlineText: 'Namaste, Nitu',
                  bsDateText: '2083-09-08 BS',
                  onViewWebsiteTap: () =>
                      AppSnackbar.info(routeContext, message: 'View website'),
                  alertText: '1 new website enquiry',
                  alertTone: StatusTone.warning,
                  onAlertTap: () => AppSnackbar.info(
                    routeContext,
                    message: 'Website enquiries',
                  ),
                  appointmentsValue: '1',
                  appointmentsSubtext: '0 done · 0 here now',
                  newPatientsValue: '0',
                  collectedAmount: 0,
                  collectedSubtext: 'Nothing yet',
                  duesAmount: 450,
                  duesSubtext: '1 bill',
                  setupCompletedSteps: 1,
                  setupTotalSteps: 8,
                  setupNextStepLabel: 'Next: Clinic details',
                  onContinueSetupTap: () =>
                      AppSnackbar.info(routeContext, message: 'Continue setup'),
                  monthTitle: 'Poush 2083 so far',
                  monthSubtitle:
                      'Compared with Mangsir 2083 up to the same day',
                  monthCollectedAmount: 0,
                  monthVisitsValue: '0',
                  monthNewPatientsValue: '2',
                  myWorkRows: <Widget>[
                    DashboardSummaryRow.text(
                      label: 'Visits today',
                      value: '0 of 1 done',
                    ),
                    DashboardSummaryRow.text(
                      label: 'Patients in treatment',
                      value: '0',
                    ),
                    DashboardSummaryRow.text(
                      label: 'Sessions this month',
                      value: '0',
                    ),
                    DashboardSummaryRow.text(
                      label: 'Assessments in draft',
                      value: '0',
                    ),
                  ],
                  billingRows: <Widget>[
                    DashboardSummaryRow.money(
                      label: 'Billed',
                      amount: 0,
                      currencySymbol: 'Rs.',
                    ),
                    DashboardSummaryRow.money(
                      label: "Left unpaid on today's bills",
                      amount: 0,
                      currencySymbol: 'Rs.',
                    ),
                    DashboardSummaryRow.text(label: 'Draft bills', value: '0'),
                  ],
                  onRefresh: () async {},
                  onOpenTodayTap: () {
                    Navigator.of(routeContext).pop();
                    setState(() => _currentIndex = 0);
                  },
                  onBookTap: () =>
                      QuickActionPreviewFlows.openBookSlot(routeContext),
                  onNewPatientTap: () =>
                      QuickActionPreviewFlows.openNewPatient(routeContext),
                ),
              ),
            );
            return;
          }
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
