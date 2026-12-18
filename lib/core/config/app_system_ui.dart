import 'package:flutter/services.dart';

/// System UI overlay styling for the light clinical theme.
abstract final class AppSystemUi {
  /// Canvas/navigation surface color matching the light theme.
  static const Color _navigationBarColor = Color(0xFFFFFFFF);
  static const Color _transparent = Color(0x00000000);

  /// Returns a [SystemUiOverlayStyle] with dark icons over a transparent
  /// status bar and a white navigation bar with dark icons.
  static SystemUiOverlayStyle get overlayStyle => const SystemUiOverlayStyle(
    statusBarColor: _transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: _navigationBarColor,
    systemNavigationBarDividerColor: Color(0xFFE5E7EB),
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// Applies [overlayStyle] globally via [SystemChrome.setSystemUIOverlayStyle].
  static void apply() {
    SystemChrome.setSystemUIOverlayStyle(overlayStyle);
  }
}
