import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/services/token_storage.dart';
import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/appointments_view_models.dart';
import '../../features/appointments/data/book_slot_models.dart';
import '../../features/appointments/pages/appointments_page.dart';
import '../../features/classes/pages/classes_page.dart';
import '../../features/conditions/pages/conditions_page.dart';
import '../../features/dashboard/widgets/dashboard_host.dart';
import '../../features/enquiries/data/enquiries_api_service.dart';
import '../../features/enquiries/data/enquiry_model.dart';
import '../../features/enquiries/pages/enquiries_page.dart';
import '../../features/more/pages/more_page.dart';
import '../../features/patients/widgets/patient_details_host.dart';
import '../../features/patients/widgets/patients_tab.dart';
import '../../features/recall/pages/recall_list_page.dart';
import '../../features/settings/pages/profile_page.dart';
import '../../features/settings/pages/settings_page.dart';
import '../../features/today/widgets/today_tab.dart';
import '../../features/waitlist/data/waitlist_api_service.dart';
import '../../features/waitlist/data/waitlist_model.dart';
import '../../features/waitlist/pages/waitlist_page.dart';
import '../theme/theme.dart';
import 'auth_gate.dart';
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
  String _selectedDayId = '2026-11-06';
  String _selectedPhysioId = 'all';
  String _selectedAppointmentFilterId = 'all';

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
      TodayTab(onProfileTap: () => _openProfile(context)),
      PatientsTab(
        onProfileTap: () => _openProfile(context),
        onPatientTap: (patient) {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (routeContext) => PatientDetailsHost(
                patientId: patient.id,
                onBookNextSession: (detail) =>
                    QuickActionPreviewFlows.openBookSlot(
                      routeContext,
                      preselectedPatient: BookSlotPatientOption(
                        id: detail.id,
                        name: detail.fullName,
                        subtitle:
                            '${detail.patientCode} · ${detail.ageGenderLabel}',
                      ),
                    ),
              ),
            ),
          );
        },
      ),
      AppointmentsPage(
        strings: NavBarPreviewData.appointmentsStrings,
        branchName: 'Kathmandu Central',
        userName: 'Sita Rai',
        hasUnreadNotifications: true,
        onProfileTap: () => _openProfile(context),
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
        onProfileTap: () => _openProfile(context),
        groups: NavBarPreviewData.moreGroups,
        onItemTap: (item) {
          if (item.id == 'dashboard') {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (routeContext) => DashboardHost(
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
          if (item.id == 'conditions') {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const ConditionsPage()),
            );
            return;
          }
          if (item.id == 'settings') {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            );
            return;
          }
          AppSnackbar.info(context, message: item.label);
        },
        onLogout: () => _handleLogout(context),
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

  void _openProfile(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ProfilePage(
          email: 'it3.navacee@gmail.com',
          phone: '',
          fullName: '',
          role: '',
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Log out',
      message: 'Are you sure you want to log out of your account?',
      confirmLabel: 'Log out',
      cancelLabel: 'Cancel',
      icon: Icons.logout_rounded,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    ApiClient.sessionToken = null;
    ApiClient.refreshToken = null;
    await TokenStorage.instance.clearTokens();
    if (!context.mounted) return;
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => const AuthGate(authenticatedChild: NavBarHost()),
      ),
      (_) => false,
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
    // Start fetching Enquiries immediately so the request runs in parallel
    // with the blurred sheet's exit transition.
    Future<EnquiriesResponseModel>? prefetchedEnquiries;
    if (selectedId == 'enquiries') {
      prefetchedEnquiries = EnquiriesApiService().fetchEnquiries(status: 'new');
      prefetchedEnquiries.ignore();
    }
    Future<WaitlistResponseModel>? prefetchedWaitlist;
    if (selectedId == 'waitlist') {
      prefetchedWaitlist = WaitlistApiService().fetchWaitlist();
      prefetchedWaitlist.ignore();
    }
    // Wait for the blurred sheet's exit transition to finish before pushing
    // so the new route never collides with the closing scrim.
    await Future<void>.delayed(const Duration(milliseconds: 230));
    if (!context.mounted) return;
    switch (selectedId) {
      case 'new_patient':
        await QuickActionPreviewFlows.openNewPatient(context);
      case 'book_slot':
        await QuickActionPreviewFlows.openBookSlot(context);
      case 'enquiries':
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                EnquiriesPage(initialLoadFuture: prefetchedEnquiries),
          ),
        );
      case 'recall_list':
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const RecallListPage()),
        );
      case 'waitlist':
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => WaitlistPage(initialLoadFuture: prefetchedWaitlist),
          ),
        );
      case 'classes':
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(builder: (_) => const ClassesPage()),
        );
      default:
        final selected = NavBarPreviewData.quickActions.firstWhere(
          (item) => item.id == selectedId,
        );
        AppSnackbar.info(context, message: selected.title);
    }
  }
}
