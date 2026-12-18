import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Animated shimmer-style skeleton box implemented purely with Flutter
/// animations (no third-party shimmer package).
class SkeletonBox extends StatefulWidget {
  /// Creates a [SkeletonBox].
  const SkeletonBox({
    this.width,
    this.height = 16,
    this.borderRadius = AppSpacing.radiusControl,
    this.isCircle = false,
    super.key,
  });

  /// Explicit width; expands to available width when null.
  final double? width;

  /// Height in dp (defaults to `16`).
  final double height;

  /// Corner radius when [isCircle] is false.
  final double borderRadius;

  /// Renders a circular placeholder using [height] as diameter when true.
  final bool isCircle;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final baseColor = colors.hoverGhost;
    final highlightColor = colors.surface;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = (_controller.value * 2.0) - 0.5;
        return Container(
          width: widget.isCircle ? widget.height : widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle
                ? null
                : BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + slide * 2, 0),
              end: Alignment(-0.5 + slide * 2, 0),
              colors: <Color>[baseColor, highlightColor, baseColor],
            ),
          ),
        );
      },
    );
  }
}
