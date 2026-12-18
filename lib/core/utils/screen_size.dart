import 'package:flutter/widgets.dart';

/// Phone viewport width classification for portrait-only layouts.
enum PhoneSizeCategory {
  /// Small phones narrower than 360 dp (down to 320 dp minimum).
  compact,

  /// Standard phones between 360 dp and 411.99 dp wide.
  regular,

  /// Large phones 412 dp wide or wider.
  large,
}

/// Viewport classification helpers derived from [MediaQuery.sizeOf].
///
/// Designed solely for subtle spacing and typography adjustments on portrait
/// phones—never for tablet or desktop breakpoints.
@immutable
class ScreenSize {
  /// Creates a [ScreenSize] from explicit logical [width] and [height].
  const ScreenSize({required this.width, required this.height});

  /// Reads the current viewport dimensions from [context].
  factory ScreenSize.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ScreenSize(width: size.width, height: size.height);
  }

  /// Logical viewport width in dp.
  final double width;

  /// Logical viewport height in dp.
  final double height;

  /// Width classification (`compact` < 360, `regular` 360–411, `large` >= 412).
  PhoneSizeCategory get category {
    if (width < 360) return PhoneSizeCategory.compact;
    if (width < 412) return PhoneSizeCategory.regular;
    return PhoneSizeCategory.large;
  }

  /// Whether the viewport width is under 360 dp.
  bool get isCompact => width < 360;

  /// Whether the viewport width is between 360 dp and 411.99 dp.
  bool get isRegular => width >= 360 && width < 412;

  /// Whether the viewport width is 412 dp or greater.
  bool get isLarge => width >= 412;

  /// Whether the viewport height is under 640 dp (e.g., 360x640 / 320x568).
  bool get isShortScreen => height < 640;

  /// Selects a value tuned to the current [PhoneSizeCategory].
  T resolve<T>({required T regular, T? compact, T? large}) {
    return switch (category) {
      PhoneSizeCategory.compact => compact ?? regular,
      PhoneSizeCategory.regular => regular,
      PhoneSizeCategory.large => large ?? regular,
    };
  }

  /// Scales vertical section gaps slightly on short or compact screens.
  double adaptiveSpacing(double base) {
    if (isShortScreen || isCompact) {
      return (base * 0.75).clamp(4.0, base);
    }
    return base;
  }
}
