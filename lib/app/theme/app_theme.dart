import 'package:flutter/material.dart';

import '../../core/config/app_system_ui.dart';
import 'app_colors.dart';
import 'app_component_themes.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Builds the Material 3 light theme for the physiotherapy clinic staff app.
///
/// Supports runtime white-label overrides for [brandPrimary] and
/// [brandSecondary] while keeping the clinical status & surface layer fixed.
abstract final class AppTheme {
  /// Returns the light [ThemeData] configured for portrait mobile phones.
  static ThemeData light({
    Color? brandPrimary,
    Color? brandSecondary,
    Locale locale = const Locale('en'),
  }) {
    final colors = AppColorsExtension.fromBrand(
      brandPrimary: brandPrimary,
      brandSecondary: brandSecondary,
    );
    final styles = AppTextStyles.build(locale);
    final transparentSurface = colors.surface.withValues(alpha: 0.0);

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: colors.brandPrimary,
      onPrimary: colors.onBrand,
      primaryContainer: colors.brandPrimarySoft,
      onPrimaryContainer: colors.brandPrimary,
      secondary: colors.brandSecondary,
      onSecondary: colors.onBrand,
      secondaryContainer: colors.brandSecondarySoft,
      onSecondaryContainer: colors.brandSecondary,
      tertiary: colors.info.text,
      onTertiary: colors.onBrand,
      tertiaryContainer: colors.info.fill,
      onTertiaryContainer: colors.info.text,
      error: colors.danger.text,
      onError: colors.onBrand,
      errorContainer: colors.danger.fill,
      onErrorContainer: colors.danger.text,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.hoverSecondary,
      surfaceContainer: colors.canvas,
      surfaceContainerHigh: colors.hoverGhost,
      surfaceContainerHighest: colors.border,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.inputBorder,
      outlineVariant: colors.border,
      shadow: colors.textPrimary,
      scrim: colors.scrim,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.surface,
      inversePrimary: colors.brandPrimarySoft,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTextStyles.fontFamily,
      fontFamilyFallback: AppTextStyles.fontFamilyFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.canvas,
      textTheme: styles.toTextTheme(colors),
      extensions: <ThemeExtension<dynamic>>[colors],
      splashFactory: InkRipple.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: transparentSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppSpacing.appBarHeight,
        centerTitle: false,
        systemOverlayStyle: AppSystemUi.overlayStyle,
        titleTextStyle: styles.headlineSm.copyWith(color: colors.textPrimary),
        shape: Border(bottom: BorderSide(color: colors.border)),
      ),
      filledButtonTheme: AppComponentThemes.filledButton(colors, styles),
      elevatedButtonTheme: AppComponentThemes.elevatedButton(colors, styles),
      outlinedButtonTheme: AppComponentThemes.outlinedButton(colors, styles),
      textButtonTheme: AppComponentThemes.textButton(colors, styles),
      iconButtonTheme: AppComponentThemes.iconButton(colors),
      inputDecorationTheme: AppComponentThemes.inputDecoration(colors, styles),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: transparentSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: BorderSide(color: colors.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.brandSelectedTint,
        disabledColor: colors.hoverSecondary,
        labelStyle: styles.labelMd.copyWith(color: colors.textSecondary),
        secondaryLabelStyle: styles.labelMd.copyWith(
          color: colors.brandPrimary,
        ),
        side: BorderSide(color: colors.inputBorder),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: transparentSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
        titleTextStyle: styles.headlineSm.copyWith(color: colors.textPrimary),
        contentTextStyle: styles.bodyMd.copyWith(color: colors.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: transparentSurface,
        modalBarrierColor: colors.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.textPrimary,
        contentTextStyle: styles.bodyMd.copyWith(color: colors.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
      ),
      navigationBarTheme: AppComponentThemes.navigationBar(colors, styles),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.brandPrimary,
        unselectedLabelColor: colors.textSecondary,
        indicatorColor: colors.brandPrimary,
        dividerColor: colors.border,
        labelStyle: styles.labelMd.copyWith(fontSize: 14),
        unselectedLabelStyle: styles.bodyMd,
      ),
      checkboxTheme: AppComponentThemes.checkbox(colors),
      radioTheme: AppComponentThemes.radio(colors),
      switchTheme: AppComponentThemes.switchTheme(colors),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: AppSpacing.listTileMinHeight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        titleTextStyle: styles.titleMd.copyWith(color: colors.textPrimary),
        subtitleTextStyle: styles.bodySm.copyWith(color: colors.textSecondary),
        selectedTileColor: colors.brandSelectedTint,
        selectedColor: colors.brandPrimary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brandPrimary,
        linearTrackColor: colors.border,
        circularTrackColor: colors.border,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.textPrimary,
          borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
        ),
        textStyle: styles.bodySm.copyWith(color: colors.surface),
        waitDuration: const Duration(milliseconds: 500),
      ),
    );
  }
}
