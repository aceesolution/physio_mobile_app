import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Fixed clinical status badge displaying an icon and uppercase label.
///
/// Colors are read strictly from the fixed clinical layer in
/// [AppColorsExtension] and never affected by white-label brand overrides.
class StatusBadge extends StatelessWidget {
  /// Creates a [StatusBadge].
  const StatusBadge({
    required this.label,
    required this.tone,
    this.icon,
    super.key,
  });

  /// Localized status text; rendered uppercase by this widget.
  final String label;

  /// Fixed clinical tone controlling foreground, fill, and border colors.
  final StatusTone tone;

  /// Optional leading icon; defaults to a semantic icon matching [tone].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final toneColors = context.appColors.status(tone);
    final textTheme = Theme.of(context).textTheme;
    final resolvedIcon = icon ?? _defaultIcon(tone);

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: toneColors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
          border: Border.all(color: toneColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(resolvedIcon, size: 14, color: toneColors.text),
            const SizedBox(width: AppSpacing.s4),
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w600,
                  color: toneColors.text,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _defaultIcon(StatusTone tone) {
    return switch (tone) {
      StatusTone.success => Icons.check_circle_outline_rounded,
      StatusTone.warning => Icons.schedule_rounded,
      StatusTone.danger => Icons.error_outline_rounded,
      StatusTone.info => Icons.info_outline_rounded,
      StatusTone.neutral => Icons.circle_outlined,
    };
  }
}
