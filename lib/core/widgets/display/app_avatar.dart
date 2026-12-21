import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../utils/extensions.dart';

/// Visual diameter presets for [AppAvatar].
enum AppAvatarSize {
  /// 32 dp diameter.
  sm(32),

  /// 40 dp diameter.
  md(40),

  /// 48 dp diameter.
  lg(48),

  /// 64 dp diameter.
  xl(64);

  const AppAvatarSize(this.dimension);

  /// Logical pixel width and height of the circular avatar.
  final double dimension;
}

/// Circular initials avatar with optional network image and graceful fallback.
class AppAvatar extends StatelessWidget {
  /// Creates an [AppAvatar].
  const AppAvatar({
    required this.name,
    this.imageUrl,
    this.size = AppAvatarSize.md,
    this.tone,
    this.semanticLabel,
    super.key,
  });

  /// Full name used to compute up to two uppercase initials.
  final String name;

  /// Optional remote avatar URL; falls back to initials on error or empty URL.
  final String? imageUrl;

  /// Diameter preset (defaults to [AppAvatarSize.md]).
  final AppAvatarSize size;

  /// Optional clinical [StatusTone] for initials fill, border, and foreground.
  /// When `null`, uses the subtle 10% brand tint.
  final StatusTone? tone;

  /// Optional screen-reader label; defaults to [name].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final initialsText = name.initials;
    final fontSize = (size.dimension * 0.36).clamp(11.0, 22.0);
    final toneColors = tone != null ? colors.status(tone!) : null;
    final fillColor = toneColors?.fill ?? colors.brandPrimarySoft;
    final borderColor =
        toneColors?.border ?? colors.brandPrimary.withValues(alpha: 0.20);
    final foregroundColor = toneColors?.text ?? colors.brandPrimary;

    Widget buildFallback() {
      return Center(
        child: initialsText.isNotEmpty
            ? Text(
                initialsText,
                style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: foregroundColor,
                ),
              )
            : Icon(
                Icons.person_outline_rounded,
                size: size.dimension * 0.52,
                color: foregroundColor,
              ),
      );
    }

    final hasUrl = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return Semantics(
      image: true,
      label: semanticLabel ?? name,
      child: Container(
        width: size.dimension,
        height: size.dimension,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fillColor,
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasUrl
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: size.dimension,
                height: size.dimension,
                errorBuilder: (_, _, _) => buildFallback(),
              )
            : buildFallback(),
      ),
    );
  }
}
