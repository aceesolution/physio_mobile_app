import 'package:flutter/material.dart';

import '../../core/widgets/widgets.dart';
import '../../features/appointments/data/appointments_view_models.dart';
import '../../features/more/data/more_view_models.dart';
import '../theme/theme.dart';
import 'quick_actions_sheet.dart';

/// Temporary preview fixtures used solely by [NavBarHost] until feature BLoCs
/// and localization delegates are connected.
abstract final class NavBarPreviewData {
  static const navItems = <AppBottomNavItem>[
    AppBottomNavItem(
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.calendar_today_rounded,
      label: 'Today',
    ),
    AppBottomNavItem(
      icon: Icons.people_outline_rounded,
      selectedIcon: Icons.people_rounded,
      label: 'Patients',
    ),
    AppBottomNavItem(
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
      label: 'Appointments',
    ),
    AppBottomNavItem(
      icon: Icons.more_horiz_rounded,
      selectedIcon: Icons.more_horiz_rounded,
      label: 'More',
    ),
  ];

  static const appointmentsStrings = AppointmentsScreenStrings(
    clinicTitle: 'CTC Physiotherapy',
    pageTitle: 'Appointments',
    physioPickerTitle: 'Select Physiotherapist',
    physioPickerHint: 'All Physiotherapists',
    physioSearchHint: 'Search physiotherapist...',
    physioEmptyMessage: 'No matching physiotherapists',
    emptyTitle: 'No matching appointments',
    emptyMessage: 'Try switching the date, physiotherapist, or status filter.',
    emptyActionLabel: 'Reset filters',
    errorTitle: 'Could not load appointments',
    errorRetryLabel: 'Retry',
    notificationsTooltip: 'Notifications',
  );

  static const appointmentDays = <AppointmentDayOption>[
    AppointmentDayOption(
      id: '2026-11-01',
      weekdayLabel: 'Sun',
      bsDayLabel: '१५',
      adDateLabel: '1 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-02',
      weekdayLabel: 'Mon',
      bsDayLabel: '१६',
      adDateLabel: '2 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-03',
      weekdayLabel: 'Tue',
      bsDayLabel: '१७',
      adDateLabel: '3 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-04',
      weekdayLabel: 'Wed',
      bsDayLabel: '१८',
      adDateLabel: '4 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-05',
      weekdayLabel: 'Thu',
      bsDayLabel: '१९',
      adDateLabel: '5 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-06',
      weekdayLabel: 'Fri',
      bsDayLabel: '२०',
      adDateLabel: '6 Nov',
    ),
    AppointmentDayOption(
      id: '2026-11-07',
      weekdayLabel: 'Sat',
      bsDayLabel: '२१',
      adDateLabel: '7 Nov',
    ),
  ];

  static const physioOptions = <AppPickerOption<String>>[
    AppPickerOption<String>(value: 'all', label: 'All Physiotherapists'),
    AppPickerOption<String>(value: 'dr_anish', label: 'Dr. Anish Joshi, PT'),
    AppPickerOption<String>(value: 'dr_maya', label: 'Dr. Maya Shrestha, PT'),
  ];

  static const appointmentFilters = <AppointmentFilterOption>[
    AppointmentFilterOption(id: 'all', label: 'All'),
    AppointmentFilterOption(id: 'booked', label: 'Booked'),
    AppointmentFilterOption(id: 'checked_in', label: 'Checked In'),
    AppointmentFilterOption(id: 'in_session', label: 'In Session'),
  ];

  static const appointments = <AppointmentListItem>[
    AppointmentListItem(
      id: 'apt_1',
      timeLabel: '09:00 AM',
      patientCode: '83G-014',
      statusLabel: 'In Session',
      statusTone: StatusTone.info,
      statusIcon: Icons.person_outline_rounded,
      patientName: 'Sita Sharma',
      ageGenderLabel: '58 F',
      conditionLabel: 'Frozen Shoulder (R)',
      sessionProgressLabel: 'Session 6/12',
      secondaryActionLabel: 'View Note',
      secondaryActionVariant: AppButtonVariant.secondary,
      primaryActionLabel: 'Bill Rs. 800',
    ),
    AppointmentListItem(
      id: 'apt_2',
      timeLabel: '10:00 AM',
      patientCode: '83G-009',
      statusLabel: 'Checked In',
      statusTone: StatusTone.success,
      statusIcon: Icons.how_to_reg_outlined,
      patientName: 'Ram Bahadur Thapa',
      ageGenderLabel: '44 M',
      conditionLabel: 'Lumbar Disc Prolapse (L4-L5)',
      sessionProgressLabel: 'Session 4/10',
      arrivalInfoLabel: 'Arrived 09:50 AM · Waiting 10m',
      secondaryActionLabel: 'Collect Dues Rs. 1,600',
      secondaryActionVariant: AppButtonVariant.warningOutline,
      primaryActionLabel: 'Send to Physio',
    ),
    AppointmentListItem(
      id: 'apt_3',
      timeLabel: '11:00 AM',
      patientCode: '83G-015',
      statusLabel: 'Booked',
      statusTone: StatusTone.neutral,
      statusIcon: Icons.schedule_rounded,
      patientName: 'Gita Gurung',
      ageGenderLabel: '32 F',
      conditionLabel: 'Cervical Spondylosis',
      sessionProgressLabel: 'First Assessment',
      secondaryActionLabel: 'Cancel',
      secondaryActionVariant: AppButtonVariant.secondary,
      primaryActionLabel: 'Check In',
    ),
  ];

  static const moreStrings = MoreScreenStrings(
    clinicTitle: 'CTC Physiotherapy',
    pageTitle: 'More',
    emptyTitle: 'No menu items available',
    errorTitle: 'Could not load menu',
    errorRetryLabel: 'Retry',
    notificationsTooltip: 'Notifications',
  );

  static const moreGroups = <MoreMenuGroup>[
    MoreMenuGroup(
      id: 'main',
      title: 'Main',
      items: <MoreMenuItem>[
        MoreMenuItem(
          id: 'dashboard',
          label: 'Dashboard',
          icon: Icons.grid_view_rounded,
        ),
      ],
    ),
    MoreMenuGroup(
      id: 'clinical',
      title: 'Clinical',
      items: <MoreMenuItem>[
        MoreMenuItem(
          id: 'conditions',
          label: 'Conditions',
          icon: Icons.medical_information_outlined,
        ),
      ],
    ),
    MoreMenuGroup(
      id: 'financial',
      title: 'Financial',
      items: <MoreMenuItem>[
        MoreMenuItem(
          id: 'billing',
          label: 'Billing',
          icon: Icons.receipt_long_outlined,
        ),
        MoreMenuItem(
          id: 'daybook',
          label: 'Day Book',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    ),
    MoreMenuGroup(
      id: 'operations',
      title: 'Operations',
      items: <MoreMenuItem>[
        MoreMenuItem(
          id: 'referrals',
          label: 'Referrals',
          icon: Icons.share_outlined,
        ),
        MoreMenuItem(
          id: 'stock',
          label: 'Stock',
          icon: Icons.inventory_2_outlined,
        ),
        MoreMenuItem(
          id: 'reports',
          label: 'Reports',
          icon: Icons.bar_chart_rounded,
        ),
        MoreMenuItem(
          id: 'campaigns',
          label: 'Campaigns',
          icon: Icons.campaign_outlined,
        ),
      ],
    ),
    MoreMenuGroup(
      id: 'clinic',
      title: 'Clinic',
      items: <MoreMenuItem>[
        MoreMenuItem(
          id: 'settings',
          label: 'Settings',
          icon: Icons.settings_outlined,
        ),
        MoreMenuItem(
          id: 'audit_log',
          label: 'Audit Log',
          icon: Icons.history_rounded,
        ),
      ],
    ),
  ];

  static const quickActions = <QuickActionItem>[
    QuickActionItem(
      id: 'new_patient',
      title: 'New Patient',
      subtitle: 'Intake & Register',
      icon: Icons.person_add_alt_1_outlined,
      isPrimary: true,
    ),
    QuickActionItem(
      id: 'book_slot',
      title: 'Book Slot',
      subtitle: 'Schedule visit',
      icon: Icons.event_available_outlined,
      tone: StatusTone.info,
    ),
    QuickActionItem(
      id: 'enquiries',
      title: 'Enquiries',
      subtitle: 'Website leads',
      icon: Icons.mark_email_unread_outlined,
      tone: StatusTone.info,
    ),
    QuickActionItem(
      id: 'recall_list',
      title: 'Recall list',
      subtitle: 'Follow-up calls',
      icon: Icons.phone_callback_outlined,
      tone: StatusTone.warning,
    ),
    QuickActionItem(
      id: 'waitlist',
      title: 'Waitlist',
      subtitle: 'Queued patients',
      icon: Icons.playlist_add_check_rounded,
      tone: StatusTone.neutral,
    ),
    QuickActionItem(
      id: 'classes',
      title: 'Classes',
      subtitle: 'Group sessions',
      icon: Icons.groups_outlined,
      tone: StatusTone.success,
    ),
  ];
}
