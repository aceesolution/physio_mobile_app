import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Complete set of mobile text styles generated for a target [Locale].
@immutable
class AppTextStyleSet {
  /// Creates an [AppTextStyleSet].
  const AppTextStyleSet({
    required this.display,
    required this.headlineLg,
    required this.headlineMd,
    required this.headlineSm,
    required this.titleMd,
    required this.bodyLg,
    required this.bodyMd,
    required this.bodySm,
    required this.labelMd,
    required this.labelSm,
    required this.numeric,
  });

  /// 28 / 36 (+2 for Nepali), w600.
  final TextStyle display;

  /// 24 / 32 (+2 for Nepali), w600.
  final TextStyle headlineLg;

  /// 20 / 28 (+2 for Nepali), w600.
  final TextStyle headlineMd;

  /// 16 / 24 (+2 for Nepali), w600.
  final TextStyle headlineSm;

  /// 15 / 22 (+2 for Nepali), w500.
  final TextStyle titleMd;

  /// 16 / 24 (+2 for Nepali), w400 (minimum size for form field inputs).
  final TextStyle bodyLg;

  /// 14 / 20 (+2 for Nepali), w400.
  final TextStyle bodyMd;

  /// 13 / 18 (+2 for Nepali), w400.
  final TextStyle bodySm;

  /// 13 / 18 (+2 for Nepali), w500.
  final TextStyle labelMd;

  /// 11 / 16 (+2 for Nepali), w500. Smallest permitted text size (11 dp).
  final TextStyle labelSm;

  /// 14 / 20 (+2 for Nepali), w500 with [FontFeature.tabularFigures] for
  /// money, Bikram Sambat dates, degrees, and vitals.
  final TextStyle numeric;

  /// Maps this scale into Material [TextTheme] using clinical text colors.
  TextTheme toTextTheme(AppColorsExtension colors) {
    return TextTheme(
      displaySmall: display.copyWith(color: colors.textPrimary),
      headlineLarge: headlineLg.copyWith(color: colors.textPrimary),
      headlineMedium: headlineMd.copyWith(color: colors.textPrimary),
      headlineSmall: headlineSm.copyWith(color: colors.textPrimary),
      titleMedium: titleMd.copyWith(color: colors.textPrimary),
      bodyLarge: bodyLg.copyWith(color: colors.textPrimary),
      bodyMedium: bodyMd.copyWith(color: colors.textPrimary),
      bodySmall: bodySm.copyWith(color: colors.textSecondary),
      labelLarge: labelMd.copyWith(color: colors.textPrimary),
      labelMedium: labelMd.copyWith(color: colors.textSecondary),
      labelSmall: labelSm.copyWith(color: colors.textSecondary),
    );
  }
}

/// Mobile typography factory using `Inter` with `Mukta` Devanagari fallback.
abstract final class AppTextStyles {
  /// Primary Latin font family.
  static const String fontFamily = 'Inter';

  /// Font fallback list supporting Devanagari (Nepali) script.
  static const List<String> fontFamilyFallback = <String>['Mukta'];

  /// Tabular figures feature for aligned monetary values, dates, and vitals.
  static const FontFeature tabularFeature = FontFeature.tabularFigures();

  /// Applies [FontFeature.tabularFigures] to any [TextStyle].
  static TextStyle tabular(TextStyle style) {
    final existing = style.fontFeatures ?? const <FontFeature>[];
    if (existing.contains(tabularFeature)) return style;
    return style.copyWith(
      fontFeatures: <FontFeature>[...existing, tabularFeature],
    );
  }

  /// Builds the full mobile type scale for [locale].
  ///
  /// Adds `+2 px` to every line height when [locale] is Nepali (`ne`) so
  /// Devanagari matras are never vertically clipped.
  static AppTextStyleSet build(Locale locale) {
    final extraLeading = locale.languageCode == 'ne' ? 2.0 : 0.0;

    TextStyle style(
      double size,
      double lineHeight,
      FontWeight weight, {
      double letterSpacing = 0.0,
      List<FontFeature>? fontFeatures,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: size,
        height: (lineHeight + extraLeading) / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        fontFeatures: fontFeatures,
      );
    }

    return AppTextStyleSet(
      display: style(28, 36, FontWeight.w600, letterSpacing: -0.4),
      headlineLg: style(24, 32, FontWeight.w600, letterSpacing: -0.3),
      headlineMd: style(20, 28, FontWeight.w600, letterSpacing: -0.2),
      headlineSm: style(16, 24, FontWeight.w600),
      titleMd: style(15, 22, FontWeight.w500),
      bodyLg: style(16, 24, FontWeight.w400),
      bodyMd: style(14, 20, FontWeight.w400),
      bodySm: style(13, 18, FontWeight.w400),
      labelMd: style(13, 18, FontWeight.w500),
      labelSm: style(11, 16, FontWeight.w500, letterSpacing: 0.2),
      numeric: style(
        14,
        20,
        FontWeight.w500,
        fontFeatures: const <FontFeature>[tabularFeature],
      ),
    );
  }

  /// Convenience builder for the tabular numeric style (`Inter` w500, 14/20).
  static TextStyle numeric({Locale locale = const Locale('en')}) =>
      build(locale).numeric;
}
