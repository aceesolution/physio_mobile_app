import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/appointments_view_models.dart';

/// Appointment card showing slot time, patient code, clinical status badge,
/// condition, session count, optional arrival/waiting note, and up to two
/// responsive action buttons.
class AppointmentListCard extends StatelessWidget {
  /// Creates an [AppointmentListCard].
  const AppointmentListCard({
    required this.item,
    this.onTap,
    this.onSecondaryAction,
    this.onPrimaryAction,
    super.key,
  });

  /// Appointment data rendered inside this card.
  final AppointmentListItem item;

  /// Optional tap callback for opening appointment details.
  final VoidCallback? onTap;

  /// Callback for the secondary action button.
  final VoidCallback? onSecondaryAction;

  /// Callback for the primary action button.
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(item.statusTone);
    final textTheme = Theme.of(context).textTheme;
    final hasSecondary =
        item.secondaryActionLabel != null &&
        item.secondaryActionLabel!.isNotEmpty;
    final hasPrimary =
        item.primaryActionLabel != null && item.primaryActionLabel!.isNotEmpty;
    final hasArrival =
        item.arrivalInfoLabel != null && item.arrivalInfoLabel!.isNotEmpty;
    final isDangerNote = item.statusTone == StatusTone.danger;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: item.patientName,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: item.statusTone == StatusTone.neutral
                  ? colors.border
                  : toneColors.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding + 3,
              AppSpacing.s12,
              AppSpacing.cardPadding,
              AppSpacing.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _TopMetaRow(item: item),
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: item.patientName,
                          style: (textTheme.titleMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                          children: <InlineSpan>[
                            if (item.ageGenderLabel.isNotEmpty)
                              TextSpan(
                                text: '  ·  ${item.ageGenderLabel}',
                                style:
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                              ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onTap != null) ...<Widget>[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.textSubtle,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final shouldStack =
                        constraints.maxWidth < 250 || textScale > 1.25;

                    final condition = Text(
                      item.conditionLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                    );
                    final session = Text(
                      item.sessionProgressLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color: colors.textSubtle,
                          fontWeight: FontWeight.w500,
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
                if (hasArrival) ...<Widget>[
                  const SizedBox(height: AppSpacing.s8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDangerNote ? colors.danger.fill : colors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDangerNote
                            ? colors.danger.border
                            : colors.border,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            isDangerNote
                                ? Icons.event_busy_outlined
                                : Icons.notes_rounded,
                            size: 13,
                            color: isDangerNote
                                ? colors.danger.text
                                : colors.textSubtle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.arrivalInfoLabel!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: isDangerNote
                                        ? colors.danger.text
                                        : colors.textSecondary,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (hasSecondary || hasPrimary) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  const AppDivider(),
                  const SizedBox(height: AppSpacing.s8),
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
          ),
        ],
      ),
    );
  }
}

class _TopMetaRow extends StatelessWidget {
  const _TopMetaRow({required this.item});

  final AppointmentListItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final timeAndCode = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            item.timeLabel,
            style: AppTextStyles.tabular(
              (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (item.patientCode.isNotEmpty) ...<Widget>[
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              item.patientCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.tabular(
                (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ],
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
            children: <Widget>[timeAndCode, const SizedBox(height: 6), badge],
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

  final AppointmentListItem item;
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
        final labelTooLong =
            (item.secondaryActionLabel?.length ?? 0) > 16 ||
            (item.primaryActionLabel?.length ?? 0) > 16;
        final stackVertically =
            bothPresent &&
            (constraints.maxWidth < 280 || textScale > 1.15 || labelTooLong);

        final secondaryBtn = hasSecondary
            ? AppButton(
                label: item.secondaryActionLabel!,
                variant: item.secondaryActionVariant,
                size: AppButtonSize.compact,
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
                size: AppButtonSize.compact,
                isFullWidth: true,
                onPressed: item.isPrimaryActionEnabled ? onPrimaryAction : null,
              )
            : null;

        if (!bothPresent) return primaryBtn ?? secondaryBtn!;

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
