import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Component-level theme builders used by [AppTheme.light].
abstract final class AppComponentThemes {
  /// Input decoration theme (52 dp height, 8 px radius, `#D1D5DB` border).
  static InputDecorationTheme inputDecoration(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      borderSide: BorderSide(color: colors.inputBorder),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      isDense: false,
      constraints: const BoxConstraints(minHeight: AppSpacing.inputHeight),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s12,
      ),
      hintStyle: styles.bodyLg.copyWith(color: colors.textSubtle),
      helperStyle: styles.bodySm.copyWith(color: colors.textSecondary),
      errorStyle: styles.bodySm.copyWith(color: colors.danger.text),
      prefixIconColor: colors.textSecondary,
      suffixIconColor: colors.textSecondary,
      border: baseBorder,
      enabledBorder: baseBorder,
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        borderSide: BorderSide(color: colors.brandPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        borderSide: BorderSide(color: colors.danger.text),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        borderSide: BorderSide(color: colors.danger.text, width: 1.5),
      ),
    );
  }

  /// Filled button theme (48 dp min height, 8 px radius, brand fill).
  static FilledButtonThemeData filledButton(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colors.brandPrimary,
        foregroundColor: colors.onBrand,
        disabledBackgroundColor: colors.border,
        disabledForegroundColor: colors.textSubtle,
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.buttonHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
        textStyle: styles.labelMd.copyWith(fontSize: 15),
        elevation: 0,
      ),
    );
  }

  /// Elevated button theme styled as secondary white surface with border.
  static ElevatedButtonThemeData elevatedButton(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.secondaryButtonText,
        surfaceTintColor: colors.surface.withValues(alpha: 0.0),
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.buttonHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          side: BorderSide(color: colors.inputBorder),
        ),
        textStyle: styles.labelMd.copyWith(fontSize: 15),
        elevation: 0,
      ),
    );
  }

  /// Outlined button theme with `#D1D5DB` border and `#374151` text.
  static OutlinedButtonThemeData outlinedButton(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.secondaryButtonText,
        disabledForegroundColor: colors.textSubtle,
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.buttonHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        side: BorderSide(color: colors.inputBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
        textStyle: styles.labelMd.copyWith(fontSize: 15),
      ),
    );
  }

  /// Text button theme with brand foreground and 48x48 dp min target.
  static TextButtonThemeData textButton(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.brandPrimary,
        disabledForegroundColor: colors.textSubtle,
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.minTouchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
        textStyle: styles.labelMd.copyWith(fontSize: 14),
      ),
    );
  }

  /// Icon button theme with 48x48 dp hit target.
  static IconButtonThemeData iconButton(AppColorsExtension colors) {
    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colors.textSecondary,
        disabledForegroundColor: colors.textSubtle,
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.minTouchTarget,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
      ),
    );
  }

  /// Checkbox theme (4 px radius, brand active fill).
  static CheckboxThemeData checkbox(AppColorsExtension colors) {
    return CheckboxThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCheckbox),
      ),
      side: BorderSide(color: colors.inputBorder, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.border;
        if (states.contains(WidgetState.selected)) return colors.brandPrimary;
        return colors.surface;
      }),
      checkColor: WidgetStatePropertyAll<Color>(colors.onBrand),
    );
  }

  /// Radio theme with brand active indicator.
  static RadioThemeData radio(AppColorsExtension colors) {
    return RadioThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.textSubtle;
        if (states.contains(WidgetState.selected)) return colors.brandPrimary;
        return colors.inputBorder;
      }),
    );
  }

  /// Switch theme with brand active track.
  static SwitchThemeData switchTheme(AppColorsExtension colors) {
    return SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? colors.onBrand
            : colors.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.border;
        if (states.contains(WidgetState.selected)) return colors.brandPrimary;
        return colors.inputBorder;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.brandPrimary.withValues(alpha: 0.0);
        }
        return colors.inputBorder;
      }),
    );
  }

  /// Navigation bar theme (64 dp height, 10% brand tint indicator).
  static NavigationBarThemeData navigationBar(
    AppColorsExtension colors,
    AppTextStyleSet styles,
  ) {
    return NavigationBarThemeData(
      height: AppSpacing.bottomNavHeight,
      backgroundColor: colors.surface,
      surfaceTintColor: colors.surface.withValues(alpha: 0.0),
      elevation: 0,
      indicatorColor: colors.brandSelectedTint,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return styles.labelSm.copyWith(
          color: isSelected ? colors.brandPrimary : colors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: AppSpacing.iconLg,
          color: isSelected ? colors.brandPrimary : colors.textSecondary,
        );
      }),
    );
  }
}
