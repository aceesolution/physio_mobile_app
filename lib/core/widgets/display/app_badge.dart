import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Compact numeric count or dot badge (e.g. for notifications, queues, or tabs).
class AppBadge extends StatelessWidget {
  /// Creates a numeric [AppBadge].
  const AppBadge({
    required this.count,
    this.maxCount = 99,
    this.tone = StatusTone.danger,
    super.key,
  }) : _isDot = false;

  /// Creates an 8 dp unread indicator dot badge without a number.
  const AppBadge.dot({this.tone = StatusTone.danger, super.key})
    : count = 1,
      maxCount = 99,
      _isDot = true;

  /// Integer count displayed inside the badge.
  final int count;

  /// Maximum count shown before truncating with `+` (defaults to `99`).
  final int maxCount;

  /// Clinical tone; defaults to [StatusTone.danger] for attention counts.
  final StatusTone tone;

  final bool _isDot;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(tone);

    if (_isDot) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: toneColors.text,
          shape: BoxShape.circle,
          border: Border.all(color: colors.surface, width: 1.5),
        ),
      );
    }

    if (count <= 0) return const SizedBox.shrink();
    final label = count > maxCount ? '$maxCount+' : '$count';

    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: toneColors.text,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTextStyles.tabular(
          (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
              .copyWith(
                fontSize: 11,
                height: 14 / 11,
                fontWeight: FontWeight.w600,
                color: colors.onBrand,
              ),
        ),
      ),
    );
  }
}
