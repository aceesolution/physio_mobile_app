import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

/// Section header styled like `TodayDoctorQueueHeader`:
/// 26x26 tinted rounded icon box + uppercase tracked label.
class StockSectionHeader extends StatelessWidget {
  const StockSectionHeader({
    required this.label,
    required this.icon,
    this.tone = StatusTone.info,
    this.trailing,
    super.key,
  });

  final String label;
  final IconData icon;
  final StatusTone tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: toneColors.fill,
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 15, color: toneColors.text),
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AppSpacing.s8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Compact KPI metric tile matching `TodayKpiGrid` styling.
class StockKpiTile extends StatelessWidget {
  const StockKpiTile({
    required this.title,
    required this.icon,
    required this.tone,
    this.valueText,
    this.amount,
    this.currencySymbol = 'Rs.',
    this.subtitle = '',
    this.subtitleColor,
    this.valueColor,
    super.key,
  });

  final String title;
  final IconData icon;
  final StatusTone tone;
  final String? valueText;
  final num? amount;
  final String currencySymbol;
  final String subtitle;
  final Color? subtitleColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      dense: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.55,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: toneColors.fill,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: toneColors.border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 15, color: toneColors.text),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (amount != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyText(
                    amount: amount!,
                    currencySymbol: currencySymbol,
                    showDecimals: false,
                    style: (textTheme.titleLarge ?? const TextStyle()).copyWith(
                      color: valueColor ?? colors.textPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                )
              else
                Text(
                  valueText?.isNotEmpty == true ? valueText! : '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tabular(
                    (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                      color: valueColor ?? colors.textPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              if (subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: subtitleColor ?? colors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Card with a signature 3px left clinical-tone accent bar matching
/// `TodayAppointmentCard`.
class StockAccentCard extends StatelessWidget {
  const StockAccentCard({
    required this.tone,
    required this.child,
    this.onTap,
    super.key,
  });

  final StatusTone tone;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: tone == StatusTone.neutral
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
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Clean section heading used inside Stock modal bottom-sheet forms.
class StockFormSectionHeader extends StatelessWidget {
  const StockFormSectionHeader({
    required this.title,
    required this.icon,
    this.subtitle,
    this.tone = StatusTone.info,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: toneColors.fill,
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 15, color: toneColors.text),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Small muted metadata pill (e.g. BS date, SKU, category).
class StockMetaPill extends StatelessWidget {
  const StockMetaPill({required this.label, this.icon, super.key});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: colors.textSecondary),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.tabular(
                (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
