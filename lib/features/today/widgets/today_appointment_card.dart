import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class TodayAppointmentCard extends StatelessWidget {
  const TodayAppointmentCard({
    required this.timeLabel,
    required this.patientCode,
    required this.statusLabel,
    required this.statusTone,
    required this.patientName,
    required this.ageGenderLabel,
    required this.conditionLabel,
    required this.sessionProgressLabel,
    this.statusIcon,
    this.secondaryActionLabel,
    this.primaryActionLabel,
    this.isSecondaryActionEnabled = true,
    this.isPrimaryActionEnabled = true,
    this.onTap,
    this.onSecondaryAction,
    this.onPrimaryAction,
    super.key,
  });

  final String timeLabel;
  final String patientCode;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;
  final String patientName;
  final String ageGenderLabel;
  final String conditionLabel;
  final String sessionProgressLabel;
  final String? secondaryActionLabel;
  final String? primaryActionLabel;
  final bool isSecondaryActionEnabled;
  final bool isPrimaryActionEnabled;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryAction;
  final VoidCallback? onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasSecondary =
        secondaryActionLabel != null && secondaryActionLabel!.isNotEmpty;
    final hasPrimary =
        primaryActionLabel != null && primaryActionLabel!.isNotEmpty;

    final toneColors = colors.status(statusTone);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: patientName,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: statusTone == StatusTone.neutral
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
                _TopMetaRow(
                  timeLabel: timeLabel,
                  patientCode: patientCode,
                  statusLabel: statusLabel,
                  statusTone: statusTone,
                  statusIcon: statusIcon,
                ),
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: patientName,
                          style: (textTheme.titleMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                          children: <InlineSpan>[
                            if (ageGenderLabel.isNotEmpty)
                              TextSpan(
                                text: '  ·  $ageGenderLabel',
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
                const SizedBox(height: AppSpacing.s4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final shouldStack =
                        constraints.maxWidth < 250 || textScale > 1.25;

                    final condition = Text(
                      conditionLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.textSecondary),
                    );

                    final session = Text(
                      sessionProgressLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color: colors.textSubtle,
                        ),
                      ),
                    );

                    if (shouldStack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          condition,
                          if (sessionProgressLabel.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            session,
                          ],
                        ],
                      );
                    }

                    return Row(
                      children: <Widget>[
                        Expanded(child: condition),
                        if (sessionProgressLabel.isNotEmpty) ...<Widget>[
                          const SizedBox(width: AppSpacing.s8),
                          Flexible(fit: FlexFit.loose, child: session),
                        ],
                      ],
                    );
                  },
                ),
                if (hasSecondary || hasPrimary) ...<Widget>[
                  const SizedBox(height: AppSpacing.s12),
                  const AppDivider(),
                  const SizedBox(height: AppSpacing.s12),
                  _ActionRow(
                    secondaryActionLabel: secondaryActionLabel,
                    primaryActionLabel: primaryActionLabel,
                    isSecondaryActionEnabled: isSecondaryActionEnabled,
                    isPrimaryActionEnabled: isPrimaryActionEnabled,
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
  const _TopMetaRow({
    required this.timeLabel,
    required this.patientCode,
    required this.statusLabel,
    required this.statusTone,
    this.statusIcon,
  });

  final String timeLabel;
  final String patientCode;
  final String statusLabel;
  final StatusTone statusTone;
  final IconData? statusIcon;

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
            timeLabel,
            style: AppTextStyles.tabular(
              (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (patientCode.isNotEmpty) ...<Widget>[
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              patientCode,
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
      label: statusLabel,
      tone: statusTone,
      icon: statusIcon,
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
    required this.hasSecondary,
    required this.hasPrimary,
    required this.isSecondaryActionEnabled,
    required this.isPrimaryActionEnabled,
    this.secondaryActionLabel,
    this.primaryActionLabel,
    this.onSecondaryAction,
    this.onPrimaryAction,
  });

  final String? secondaryActionLabel;
  final String? primaryActionLabel;
  final bool isSecondaryActionEnabled;
  final bool isPrimaryActionEnabled;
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

        final isCancel = secondaryActionLabel?.trim().toLowerCase() == 'cancel';
        final secondaryBtn = hasSecondary
            ? AppButton(
                label: secondaryActionLabel!,
                variant: isCancel
                    ? AppButtonVariant.dangerOutline
                    : AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                isFullWidth: true,
                onPressed: isSecondaryActionEnabled ? onSecondaryAction : null,
              )
            : null;

        final primaryBtn = hasPrimary
            ? AppButton(
                label: primaryActionLabel!,
                variant: AppButtonVariant.primary,
                size: AppButtonSize.compact,
                isFullWidth: true,
                onPressed: isPrimaryActionEnabled ? onPrimaryAction : null,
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
