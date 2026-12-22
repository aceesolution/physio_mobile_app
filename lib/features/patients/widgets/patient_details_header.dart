import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_details_models.dart';

/// Top identity header card for [PatientDetailsPage] showing avatar, name,
/// patient code/age/sex, clinical status badge, and full-width Call action.
class PatientDetailsHeader extends StatelessWidget {
  /// Creates a [PatientDetailsHeader].
  const PatientDetailsHeader({
    required this.profile,
    required this.callLabel,
    this.onCall,
    super.key,
  });

  /// Patient identity and status data.
  final PatientDetailsProfile profile;

  /// Localized label for the Call button.
  final String callLabel;

  /// Callback invoked when the Call button is tapped; `null` disables it.
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final meta = profile.ageGenderLabel.isNotEmpty
        ? '${profile.patientCode} · ${profile.ageGenderLabel}'
        : profile.patientCode;

    final badge = StatusBadge(
      label: profile.statusLabel,
      tone: profile.statusTone,
      icon: profile.statusIcon,
    );

    final identityText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          profile.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
          ),
        ),
        if (meta.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.tabular(
              (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppAvatar(
                name: profile.name,
                imageUrl: profile.imageUrl,
                tone: profile.avatarTone,
                size: AppAvatarSize.lg,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    if (constraints.maxWidth < 210 || textScale > 1.25) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          identityText,
                          const SizedBox(height: AppSpacing.s4),
                          badge,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: identityText),
                        const SizedBox(width: AppSpacing.s8),
                        badge,
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: callLabel,
            variant: AppButtonVariant.secondary,
            leadingIcon: Icons.call_outlined,
            isFullWidth: true,
            onPressed: onCall,
          ),
        ],
      ),
    );
  }
}
