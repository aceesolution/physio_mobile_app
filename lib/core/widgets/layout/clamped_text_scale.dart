import 'package:flutter/widgets.dart';

/// Clamps the inherited system text scale factor for a widget subtree.
///
/// Defaults to `0.9`–`1.3` to preserve accessible scaling on portrait phones
/// without causing layout clipping or overflow.
class ClampedTextScale extends StatelessWidget {
  /// Creates a [ClampedTextScale] wrapper.
  const ClampedTextScale({
    required this.child,
    this.minScale = 0.9,
    this.maxScale = 1.3,
    super.key,
  }) : assert(maxScale >= minScale, 'maxScale must be >= minScale');

  /// Minimum permitted text scale factor (defaults to `0.9`).
  final double minScale;

  /// Maximum permitted text scale factor (defaults to `1.3`).
  final double maxScale;

  /// Subtree that receives the clamped [TextScaler].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: minScale,
      maxScaleFactor: maxScale,
      child: child,
    );
  }
}
