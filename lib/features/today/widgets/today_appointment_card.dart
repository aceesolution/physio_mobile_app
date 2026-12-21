import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/today_view_models.dart';

/// Appointment card displaying visit time, patient code, clinical status badge,
/// condition, session progress, and inline clinical/billing actions.
class TodayAppointmentCard extends StatelessWidget {
  /// Creates a [TodayAppointmentCard].
  const TodayAppointmentCard({
    required this.item,
    this.onTap,
    this.onSecondaryAction,
    this.onPrimaryAction,
    super.key,
  });

  /// Appointment data rendered inside the card.
  final TodayQueueItem item;

  /// Optional tap callback for opening the appointment or patient details.
  final VoidCallback? onTap;

  /// Callback for the secondary outlined action (e.g. `"View Note"`).
  final VoidCallback? onSecondaryAction;

  /// Callback for the primary brand action (e.g. `"Bill Rs. 800"`).
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasSecondary =
        item.secondaryActionLabel != null &&
        item.secondaryActionLabel!.isNotEmpty;
    final hasPrimary =
        item.primaryActionLabel != null && item.primaryActionLabel!.isNotEmpty;

    return AppCard(
      onTap: onTap,
      semanticLabel: item.patientName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _TopMetaRow(item: item),
          const SizedBox(height: AppSpacing.s8),
          Text.rich(
            TextSpan(
              text: item.patientName,
              style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
              ),
              children: <InlineSpan>[
                if (item.ageGenderLabel.isNotEmpty)
                  TextSpan(
                    text: '  ·  ${item.ageGenderLabel}',
                    style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s8),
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
                  color: colors.textSecondary,
                ),
              );

              final session = Text(
                item.sessionProgressLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              );

              if (shouldStack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    condition,
                    if (item.sessionProgressLabel.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      session,
                    ],
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: condition),
                  if (item.sessionProgressLabel.isNotEmpty) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(fit: FlexFit.loose, child: session),
                  ],
                ],
              );
            },
          ),
          if (hasSecondary || hasPrimary) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            _ActionRow(
              item: item,
              hasSecondary: hasSecondary,
              hasPrimary: hasPrimary,
              onSecondaryAction: onSecondaryAction,
              onPrimaryAction: onPrimaryAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _TopMetaRow extends StatelessWidget {
  const _TopMetaRow({required this.item});

  final TodayQueueItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final timeAndCode = Text.rich(
      TextSpan(
        text: item.timeLabel,
        style: AppTextStyles.tabular(
          (textTheme.labelMedium ?? const TextStyle()).copyWith(
            color: colors.info.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: <InlineSpan>[
          if (item.patientCode.isNotEmpty)
            TextSpan(
              text: '  •  ${item.patientCode}',
              style: AppTextStyles.tabular(
                (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    final badge = StatusBadge(
      label: item.statusLabel,
      tone: item.statusTone,
      icon: item.statusIcon,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 250 || textScale > 1.25) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              timeAndCode,
              const SizedBox(height: AppSpacing.s4),
              badge,
            ],
          );
        }

        return Row(
          children: <Widget>[
            Expanded(child: timeAndCode),
            const SizedBox(width: AppSpacing.s8),
            badge,
          ],
        );
      },
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.item,
    required this.hasSecondary,
    required this.hasPrimary,
    this.onSecondaryAction,
    this.onPrimaryAction,
  });

  final TodayQueueItem item;
  final bool hasSecondary;
  final bool hasPrimary;
  final VoidCallback? onSecondaryAction;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final bothPresent = hasSecondary && hasPrimary;
        final stackVertically =
            bothPresent && (constraints.maxWidth < 260 || textScale > 1.2);

        final secondaryBtn = hasSecondary
            ? AppButton(
                label: item.secondaryActionLabel!,
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: item.isSecondaryActionEnabled
                    ? onSecondaryAction
                    : null,
              )
            : null;

        final primaryBtn = hasPrimary
            ? AppButton(
                label: item.primaryActionLabel!,
                variant: AppButtonVariant.primary,
                isFullWidth: true,
                onPressed: item.isPrimaryActionEnabled ? onPrimaryAction : null,
              )
            : null;

        if (!bothPresent) {
          return primaryBtn ?? secondaryBtn!;
        }

        if (stackVertically) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              primaryBtn!,
              const SizedBox(height: AppSpacing.s8),
              secondaryBtn!,
            ],
          );
        }

        return Row(
          children: <Widget>[
            Expanded(child: secondaryBtn!),
            const SizedBox(width: AppSpacing.s8),
            Expanded(child: primaryBtn!),
          ],
        );
      },
    );
  }
}
