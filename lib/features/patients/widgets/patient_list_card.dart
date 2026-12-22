import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patients_view_models.dart';

/// Directory card displaying a patient's initials avatar, demographics, status
/// badge, primary condition, session label, and treatment progress bar.
class PatientListCard extends StatelessWidget {
  /// Creates a [PatientListCard].
  const PatientListCard({required this.item, this.onTap, super.key});

  /// Patient summary rendered in this card.
  final PatientListItem item;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final clampedProgress = item.progressValue.clamp(0.0, 1.0);
    final metaText = item.ageGenderLabel.isNotEmpty
        ? '${item.patientCode} · ${item.ageGenderLabel}'
        : item.patientCode;

    return AppCard(
      onTap: onTap,
      semanticLabel: item.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _HeaderRow(item: item, metaText: metaText),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final shouldStack =
                  constraints.maxWidth < 250 || textScale > 1.25;

              final condition = Text(
                item.conditionLabel,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                ),
              );

              final progressText = Text(
                item.progressLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: item.isProgressHighlighted
                        ? colors.info.text
                        : colors.textSecondary,
                    fontWeight: item.isProgressHighlighted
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
                    if (item.progressLabel.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      progressText,
                    ],
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: condition),
                  if (item.progressLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(fit: FlexFit.loose, child: progressText),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.s8),
          AppLinearLoader(
            value: clampedProgress,
            minHeight: 6,
            color: colors.brandPrimary,
            backgroundColor: colors.border,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            semanticLabel: item.progressLabel,
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.item, required this.metaText});

  final PatientListItem item;
  final String metaText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final badge = StatusBadge(
      label: item.statusLabel,
      tone: item.statusTone,
      icon: item.statusIcon,
    );

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          item.name,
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
          name: item.name,
          imageUrl: item.imageUrl,
          size: AppAvatarSize.md,
          tone: item.avatarTone,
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
