import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Surface card with 12 px radius, 1 px `#E5E7EB` border, Level 1 shadow,
/// optional header/footer slots, dense spacing option, and tap ripple.
class AppCard extends StatelessWidget {
  /// Creates an [AppCard].
  const AppCard({
    required this.child,
    this.header,
    this.footer,
    this.onTap,
    this.dense = false,
    this.padding,
    this.borderColor,
    this.backgroundColor,
    this.semanticLabel,
    super.key,
  });

  /// Primary card body widget.
  final Widget child;

  /// Optional header rendered above a 1 px bottom divider.
  final Widget? header;

  /// Optional footer rendered below a 1 px top divider.
  final Widget? footer;

  /// Optional tap callback enabling ripple feedback.
  final VoidCallback? onTap;

  /// Uses 12 dp inner padding instead of 16 dp when true.
  final bool dense;

  /// Optional custom body padding overriding [dense].
  final EdgeInsetsGeometry? padding;

  /// Optional border color override (defaults to `colors.border`).
  final Color? borderColor;

  /// Optional background color override (defaults to `colors.surface`).
  final Color? backgroundColor;

  /// Optional semantics label when [onTap] is provided.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final padValue = dense
        ? AppSpacing.denseCardPadding
        : AppSpacing.cardPadding;
    final effectivePadding = padding ?? EdgeInsets.all(padValue);
    final headerFooterPadding = EdgeInsets.symmetric(
      horizontal: padValue,
      vertical: AppSpacing.s12,
    );

    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (header != null) ...<Widget>[
          Padding(padding: headerFooterPadding, child: header!),
          Divider(height: 1, thickness: 1, color: colors.border),
        ],
        Padding(padding: effectivePadding, child: child),
        if (footer != null) ...<Widget>[
          Divider(height: 1, thickness: 1, color: colors.border),
          Padding(padding: headerFooterPadding, child: footer!),
        ],
      ],
    );

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: borderColor ?? colors.border),
        boxShadow: AppElevation.level1,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                child: inner,
              )
            : inner,
      ),
    );

    if (onTap == null) return card;
    return Semantics(button: true, label: semanticLabel, child: card);
  }
}
