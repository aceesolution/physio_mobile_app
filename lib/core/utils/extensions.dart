import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import 'screen_size.dart';

/// Design-system convenience getters on [BuildContext].
extension AppBuildContextX on BuildContext {
  /// Returns the active [AppColorsExtension] palette.
  AppColorsExtension get colors => appColors;

  /// Returns the active Material [TextTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Returns the current portrait phone [ScreenSize] classification.
  ScreenSize get screenSize => ScreenSize.of(this);

  /// Dismisses the on-screen keyboard if any node currently holds focus.
  void hideKeyboard() {
    final focus = FocusScope.of(this);
    if (!focus.hasPrimaryFocus && focus.focusedChild != null) {
      focus.unfocus();
    }
  }

  /// Bottom safe-area inset (gesture bar / home indicator) in dp.
  double get safeAreaBottom => MediaQuery.paddingOf(this).bottom;
}

/// String formatting helpers for clinical UI display.
extension AppStringX on String {
  /// Returns up to two uppercase initials from whitespace-separated words.
  String get initials {
    final parts = trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  /// Uppercases the first character while keeping the remainder unchanged.
  String get capitalize {
    final trimmed = trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.length == 1) return trimmed.toUpperCase();
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  /// Whether the string is empty or contains only whitespace.
  bool get isBlank => trim().isEmpty;
}

/// Numeric helpers for spacing and safe bounds.
extension AppNumX on num {
  /// Clamps this value as a `double` between [min] and [max].
  double clampDouble(double min, double max) => toDouble().clamp(min, max);
}
