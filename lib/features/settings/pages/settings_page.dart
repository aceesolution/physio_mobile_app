import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/branch_hours_tab.dart';
import '../widgets/change_password_tab.dart';
import '../widgets/clinic_details_tab.dart';
import '../widgets/staff_settings_tab.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    this.pageTitle = 'Settings',
    this.clinicGroupTitle = 'Clinic',
    this.teamGroupTitle = 'Team',
    this.securityGroupTitle = 'Security',
    this.clinicDetailsTitle = 'Clinic details',
    this.clinicDetailsSubtitle = 'Name, contact, address & PAN',
    this.branchHoursTitle = 'Branch & hours',
    this.branchHoursSubtitle = 'Locations & opening schedules',
    this.staffTitle = 'Staff',
    this.staffSubtitle = 'Team accounts & roles',
    this.changePasswordTitle = 'Change password',
    this.changePasswordSubtitle = 'Update your account password',
    this.clinicDetailsPage,
    this.branchHoursPage,
    this.staffPage,
    this.changePasswordPage,
    super.key,
  });

  final String pageTitle;
  final String clinicGroupTitle;
  final String teamGroupTitle;
  final String securityGroupTitle;
  final String clinicDetailsTitle;
  final String clinicDetailsSubtitle;
  final String branchHoursTitle;
  final String branchHoursSubtitle;
  final String staffTitle;
  final String staffSubtitle;
  final String changePasswordTitle;
  final String changePasswordSubtitle;
  final Widget? clinicDetailsPage;
  final Widget? branchHoursPage;
  final Widget? staffPage;
  final Widget? changePasswordPage;

  void _openSection(BuildContext context, String title, Widget body) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppScaffold(
          usePagePadding: false,
          appBar: AppAppBar(title: title, toolbarHeight: 60),
          body: body,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: pageTitle, toolbarHeight: 60),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s20,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SettingsSection(
              title: clinicGroupTitle,
              children: <Widget>[
                _SettingsNavTile(
                  icon: Icons.local_hospital_outlined,
                  tone: StatusTone.info,
                  title: clinicDetailsTitle,
                  subtitle: clinicDetailsSubtitle,
                  onTap: () => _openSection(
                    context,
                    clinicDetailsTitle,
                    clinicDetailsPage ?? const ClinicDetailsTab(),
                  ),
                ),
                const AppDivider(),
                _SettingsNavTile(
                  icon: Icons.schedule_outlined,
                  tone: StatusTone.success,
                  title: branchHoursTitle,
                  subtitle: branchHoursSubtitle,
                  onTap: () => _openSection(
                    context,
                    branchHoursTitle,
                    branchHoursPage ?? const BranchHoursTab(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            _SettingsSection(
              title: teamGroupTitle,
              children: <Widget>[
                _SettingsNavTile(
                  icon: Icons.groups_outlined,
                  tone: StatusTone.info,
                  title: staffTitle,
                  subtitle: staffSubtitle,
                  onTap: () => _openSection(
                    context,
                    staffTitle,
                    staffPage ?? const StaffSettingsTab(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            _SettingsSection(
              title: securityGroupTitle,
              children: <Widget>[
                _SettingsNavTile(
                  icon: Icons.lock_outline_rounded,
                  tone: StatusTone.warning,
                  title: changePasswordTitle,
                  subtitle: changePasswordSubtitle,
                  onTap: () => _openSection(
                    context,
                    changePasswordTitle,
                    changePasswordPage ?? const ChangePasswordTab(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.s4,
            bottom: AppSpacing.s8,
          ),
          child: Text(
            title.toUpperCase(),
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ],
    );
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final StatusTone tone;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: toneColors.fill,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    border: Border.all(color: toneColors.border),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    size: AppSpacing.iconMd,
                    color: toneColors.text,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.titleMedium ?? const TextStyle())
                            .copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                      ),
                      if (subtitle.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppSpacing.iconMd,
                  color: colors.textSubtle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
