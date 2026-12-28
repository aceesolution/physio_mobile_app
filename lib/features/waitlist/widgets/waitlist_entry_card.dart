import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/waitlist_model.dart';

class WaitlistEntryCard extends StatelessWidget {
  const WaitlistEntryCard({required this.entry, this.onTap, super.key});

  final WaitlistEntryModel entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final toneColors = colors.status(entry.statusTone);
    final successTone = colors.status(StatusTone.success);
    final displayName = entry.name.isNotEmpty ? entry.name : 'Unnamed patient';
    final subtitleParts = <String>[
      if (entry.displayKind.isNotEmpty) entry.displayKind,
      if (entry.displayWhen.isNotEmpty) entry.displayWhen,
    ];

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: displayName,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: entry.statusTone == StatusTone.neutral
                  ? colors.border
                  : toneColors.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textScale = MediaQuery.textScalerOf(
                            context,
                          ).scale(1);
                          final stack =
                              constraints.maxWidth < 250 || textScale > 1.25;
                          final identity = Row(
                            children: <Widget>[
                              AppAvatar(
                                name: displayName,
                                size: AppAvatarSize.md,
                                tone: entry.statusTone,
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          (textTheme.titleMedium ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: -0.2,
                                              ),
                                    ),
                                    if (entry.code.isNotEmpty ||
                                        subtitleParts.isNotEmpty) ...<Widget>[
                                      const SizedBox(height: 2),
                                      Text(
                                        <String>[
                                          if (entry.code.isNotEmpty) entry.code,
                                          ...subtitleParts,
                                        ].join(' · '),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            (textTheme.bodySmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSecondary,
                                                ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          );
                          final badge = StatusBadge(
                            label: entry.statusLabel,
                            tone: entry.statusTone,
                          );

                          if (stack) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                identity,
                                const SizedBox(height: AppSpacing.s8),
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
                      const SizedBox(height: AppSpacing.s12),
                      Wrap(
                        spacing: AppSpacing.s12,
                        runSpacing: AppSpacing.s4,
                        children: <Widget>[
                          if (entry.phone.isNotEmpty)
                            _MetaItem(
                              icon: Icons.phone_outlined,
                              text: entry.phone,
                              tabular: true,
                            ),
                          if (entry.dateRangeLabel.isNotEmpty)
                            _MetaItem(
                              icon: Icons.calendar_today_outlined,
                              text: entry.dateRangeLabel,
                              tabular: true,
                            ),
                          if (entry.branchName.isNotEmpty)
                            _MetaItem(
                              icon: Icons.location_on_outlined,
                              text: entry.branchName,
                            ),
                          if (entry.physioName.isNotEmpty)
                            _MetaItem(
                              icon: Icons.medical_services_outlined,
                              text: entry.physioName,
                            ),
                        ],
                      ),
                      if (entry.weekdays.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: entry.weekdays.map((day) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.brandSelectedTint,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusPill,
                                ),
                                border: Border.all(color: colors.brandPrimary),
                              ),
                              child: Text(
                                day,
                                style:
                                    (textTheme.labelSmall ?? const TextStyle())
                                        .copyWith(
                                          color: colors.brandPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (entry.note.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          entry.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                color: colors.textSecondary,
                                height: 1.4,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (entry.openings.isNotEmpty) ...<Widget>[
                  Divider(height: 1, thickness: 1, color: colors.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.cardPadding,
                      vertical: 10,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: successTone.fill,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.event_available_outlined,
                            size: 14,
                            color: successTone.text,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            entry.openings.length == 1
                                ? '1 matching slot open'
                                : '${entry.openings.length} matching slots open',
                            style: (textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  color: successTone.text,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: colors.textSubtle,
                        ),
                      ],
                    ),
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

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
    this.tabular = false,
  });

  final IconData icon;
  final String text;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = (textTheme.labelSmall ?? const TextStyle()).copyWith(
      color: colors.textSubtle,
      fontWeight: FontWeight.w500,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: colors.textSubtle),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tabular ? AppTextStyles.tabular(baseStyle) : baseStyle,
          ),
        ),
      ],
    );
  }
}
