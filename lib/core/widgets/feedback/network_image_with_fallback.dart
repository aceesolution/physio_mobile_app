import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import 'skeleton_box.dart';

/// Remote image renderer with animated skeleton loading state and graceful
/// fallback on empty or failed URLs.
class NetworkImageWithFallback extends StatelessWidget {
  /// Creates a [NetworkImageWithFallback].
  const NetworkImageWithFallback({
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = AppSpacing.radiusControl,
    this.fit = BoxFit.cover,
    this.fallback,
    this.fallbackIcon = Icons.image_not_supported_outlined,
    this.semanticLabel,
    super.key,
  });

  /// Remote image URL; triggers fallback immediately when null or empty.
  final String? imageUrl;

  /// Optional image width in dp.
  final double? width;

  /// Optional image height in dp.
  final double? height;

  /// Corner rounding applied around the image and fallback box.
  final double borderRadius;

  /// How the image should be inscribed into the space allocated.
  final BoxFit fit;

  /// Custom fallback widget overriding [fallbackIcon].
  final Widget? fallback;

  /// Icon rendered in the default fallback box.
  final IconData fallbackIcon;

  /// Optional accessibility description for the image.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasUrl = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget buildFallback() {
      return fallback ??
          Container(
            width: width,
            height: height,
            color: colors.hoverGhost,
            alignment: Alignment.center,
            child: Icon(
              fallbackIcon,
              size: AppSpacing.iconLg,
              color: colors.textSubtle,
            ),
          );
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: hasUrl
              ? Image.network(
                  imageUrl!,
                  width: width,
                  height: height,
                  fit: fit,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SkeletonBox(
                      width: width,
                      height: height ?? 120,
                      borderRadius: borderRadius,
                    );
                  },
                  errorBuilder: (_, _, _) => buildFallback(),
                )
              : buildFallback(),
        ),
      ),
    );
  }
}
