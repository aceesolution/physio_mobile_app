import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';

class ReferralsDoctorsTab extends StatelessWidget {
  const ReferralsDoctorsTab({
    required this.doctors,
    required this.onRefresh,
    this.searchController,
    this.onSearchChanged,
    this.onSearchSubmitted,
    this.onClearSearch,
    this.onFestivalGreetingTap,
    this.onAddDoctorTap,
    this.onCreateDoctorPortalTap,
    this.onDoctorTap,
    this.searchHint = 'Name, NMC no., phone or hospital',
    this.festivalGreetingLabel = 'Festival greeting',
    this.addDoctorLabel = 'Add doctor',
    this.createPortalLabel = 'Create doctor portal',
    this.emptyTitle = 'No doctors yet',
    this.emptyMessage =
        'Add the doctors who refer patients to you, then invite them to the doctor portal.',
    super.key,
  });

  final List<ReferralDoctorItem> doctors;
  final RefreshCallback onRefresh;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback? onClearSearch;
  final VoidCallback? onFestivalGreetingTap;
  final VoidCallback? onAddDoctorTap;
  final VoidCallback? onCreateDoctorPortalTap;
  final ValueChanged<ReferralDoctorItem>? onDoctorTap;
  final String searchHint;
  final String festivalGreetingLabel;
  final String addDoctorLabel;
  final String createPortalLabel;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final s = AppStrings.of(context);

    return RefreshIndicator(
      color: colors.brandPrimary,
      backgroundColor: colors.surface,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s16,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        children: <Widget>[
          AppSearchField(
            controller: searchController,
            hintText: searchHint == 'Name, NMC no., phone or hospital'
                ? s.doctorSearchHint
                : searchHint,
            clearTooltip: s.clearSearch,
            onChanged: onSearchChanged,
            onSubmitted: onSearchSubmitted,
            onClear: onClearSearch,
          ),
          const AppGap.s12(),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              AppButton(
                label: festivalGreetingLabel == 'Festival greeting'
                    ? s.festivalGreeting
                    : festivalGreetingLabel,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: onFestivalGreetingTap,
              ),
              AppButton(
                label: addDoctorLabel == 'Add doctor'
                    ? s.addDoctor
                    : addDoctorLabel,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: onAddDoctorTap,
              ),
              AppButton(
                label: createPortalLabel == 'Create doctor portal'
                    ? s.createDoctorPortal
                    : createPortalLabel,
                size: AppButtonSize.compact,
                onPressed: onCreateDoctorPortalTap,
              ),
            ],
          ),
          const AppGap.s16(),
          if (doctors.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s32,
              ),
              child: EmptyState(
                icon: Icons.medical_services_outlined,
                title: emptyTitle == 'No doctors yet'
                    ? s.noDoctorsYet
                    : emptyTitle,
                message: emptyMessage.startsWith('Add the doctors who refer')
                    ? s.noDoctorsMessage
                    : emptyMessage,
              ),
            )
          else
            ...List<Widget>.generate(doctors.length, (index) {
              final doctor = doctors[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < doctors.length - 1 ? AppSpacing.s12 : 0,
                ),
                child: _DoctorCard(
                  doctor: doctor,
                  onTap: onDoctorTap != null
                      ? () => onDoctorTap!(doctor)
                      : null,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({required this.doctor, this.onTap});

  final ReferralDoctorItem doctor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final subtitleParts = <String>[
      if (doctor.specialty.isNotEmpty) doctor.specialty,
      if (doctor.hospital.isNotEmpty) doctor.hospital,
    ];
    final contactParts = <String>[
      if (doctor.nmcNumber.isNotEmpty) 'NMC ${doctor.nmcNumber}',
      if (doctor.phone.isNotEmpty) doctor.phone,
      if (doctor.email.isNotEmpty) doctor.email,
    ];

    return AppCard(
      dense: true,
      onTap: onTap,
      semanticLabel: doctor.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppAvatar(name: doctor.name, size: AppAvatarSize.sm),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      doctor.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.titleSmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    if (subtitleParts.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.bodySmall ?? const TextStyle())
                            .copyWith(color: colors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (doctor.statusLabel.isNotEmpty ||
                  doctor.hasPortalAccess) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: StatusBadge(
                    label: doctor.statusLabel.isNotEmpty
                        ? doctor.statusLabel
                        : 'Portal',
                    tone: doctor.statusLabel.isNotEmpty
                        ? doctor.statusTone
                        : StatusTone.success,
                  ),
                ),
              ],
            ],
          ),
          if (contactParts.isNotEmpty) ...<Widget>[
            const AppGap.s8(),
            Text(
              contactParts.join(' · '),
              style: AppTextStyles.tabular(
                (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ),
          ],
          if (doctor.referralsCount != null ||
              doctor.visitedCount != null ||
              doctor.revenueAmount != null) ...<Widget>[
            const AppGap.s8(),
            Wrap(
              spacing: AppSpacing.s12,
              runSpacing: 4,
              children: <Widget>[
                if (doctor.referralsCount != null)
                  Text(
                    '${AppStrings.of(context).referralsTitle}: ${doctor.referralsCount}',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (doctor.visitedCount != null)
                  Text(
                    '${AppStrings.of(context).visitedLabel}: ${doctor.visitedCount}',
                    style: AppTextStyles.tabular(
                      (textTheme.labelSmall ?? const TextStyle()).copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (doctor.revenueAmount != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${AppStrings.of(context).revenueLabel}: ',
                        style: (textTheme.labelSmall ?? const TextStyle())
                            .copyWith(color: colors.textSecondary),
                      ),
                      Flexible(
                        child: MoneyText(
                          amount: doctor.revenueAmount!,
                          currencySymbol: 'Rs.',
                          showDecimals: false,
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
