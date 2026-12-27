import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class PatientListCard extends StatelessWidget {
  const PatientListCard({
    required this.name,
    required this.patientCode,
    required this.ageGenderLabel,
    required this.statusLabel,
    required this.statusTone,
    required this.conditionLabel,
    required this.progressLabel,
    this.progressValue,
    this.isProgressHighlighted = false,
    this.statusIcon,
    this.avatarTone,
    this.imageUrl,
    this.onTap,
    super.key,
  });

  final String name;
  final String patientCode;
  final String ageGenderLabel;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final String conditionLabel;
  final String progressLabel;
  final double? progressValue;
  final bool isProgressHighlighted;
  final StatusTone? avatarTone;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final clampedProgress = progressValue?.clamp(0.0, 1.0);
    final metaText = ageGenderLabel.isNotEmpty
        ? '$patientCode · $ageGenderLabel'
        : patientCode;

    return AppCard(
      onTap: onTap,
      semanticLabel: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _HeaderRow(
            name: name,
            metaText: metaText,
            statusLabel: statusLabel,
            statusTone: statusTone,
            statusIcon: statusIcon,
            avatarTone: avatarTone,
            imageUrl: imageUrl,
          ),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final shouldStack =
                  constraints.maxWidth < 250 || textScale > 1.25;

              final condition = Text(
                conditionLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                ),
              );

              final progressText = Text(
                progressLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: isProgressHighlighted
                        ? colors.info.text
                        : colors.textSecondary,
                    fontWeight: isProgressHighlighted
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
                ),
              );

              if (shouldStack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    condition,
                    if (progressLabel.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      progressText,
                    ],
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: condition),
                  if (progressLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(fit: FlexFit.loose, child: progressText),
                  ],
                ],
              );
            },
          ),
          if (clampedProgress != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            AppLinearLoader(
              value: clampedProgress,
              minHeight: 6,
              color: colors.brandPrimary,
              backgroundColor: colors.border,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              semanticLabel: progressLabel,
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.name,
    required this.metaText,
    required this.statusLabel,
    required this.statusTone,
    this.statusIcon,
    this.avatarTone,
    this.imageUrl,
  });

  final String name;
  final String metaText;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final StatusTone? avatarTone;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final badge = StatusBadge(
      label: statusLabel,
      tone: statusTone,
      icon: statusIcon,
    );

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (metaText.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            metaText,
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppAvatar(
          name: name,
          imageUrl: imageUrl,
          size: AppAvatarSize.md,
          tone: avatarTone,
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
                    identity,
                    const SizedBox(height: AppSpacing.s4),
                    badge,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: identity),
                  const SizedBox(width: AppSpacing.s8),
                  badge,
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
