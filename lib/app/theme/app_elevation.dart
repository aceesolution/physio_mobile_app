import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Elevation shadow tokens for the clinical light theme.
abstract final class AppElevation {
  static const Color _shadowBase = AppColors.textPrimary;

  /// Level 0: flat surface with no shadow.
  static const List<BoxShadow> level0 = <BoxShadow>[];

  /// Level 1 (cards): subtle crisp elevation paired with a 1 px `#E5E7EB` border.
  static final List<BoxShadow> level1 = <BoxShadow>[
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.05),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.05),
      blurRadius: 2,
      spreadRadius: -1,
      offset: const Offset(0, 1),
    ),
  ];

  /// Level 2 (dropdowns, menus, popovers): medium elevation with border.
  static final List<BoxShadow> level2 = <BoxShadow>[
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.07),
      blurRadius: 6,
      spreadRadius: -1,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.05),
      blurRadius: 4,
      spreadRadius: -2,
      offset: const Offset(0, 2),
    ),
  ];

  /// Level 3 (dialogs, bottom sheets): high modal elevation.
  static final List<BoxShadow> level3 = <BoxShadow>[
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.08),
      blurRadius: 25,
      spreadRadius: -5,
      offset: const Offset(0, 20),
    ),
    BoxShadow(
      color: _shadowBase.withValues(alpha: 0.04),
      blurRadius: 10,
      spreadRadius: -6,
      offset: const Offset(0, 8),
    ),
  ];

  /// Card decoration combining [AppColors.surface], 1 px border, and [level1].
  static BoxDecoration cardDecoration({
    Color? color,
    Color? borderColor,
    double radius = AppSpacing.radiusCard,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppColors.border),
      boxShadow: level1,
    );
  }

  /// Menu/dropdown decoration combining [AppColors.surface], 1 px border, and [level2].
  static BoxDecoration menuDecoration({
    Color? color,
    Color? borderColor,
    double radius = AppSpacing.radiusControl,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? AppColors.border),
      boxShadow: level2,
    );
  }
}
