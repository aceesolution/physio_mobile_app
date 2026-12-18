import 'package:flutter/material.dart';

/// Semantic clinical status tones independent of white-label brand colors.
enum StatusTone {
  /// Discharged, paid, completed, or healthy state.
  success,

  /// Pending, partial payment, or follow-up due state.
  warning,

  /// Acute, missed, overdue, or destructive state.
  danger,

  /// Scheduled, active rehab, or informational state.
  info,

  /// Archived, draft, or inactive state.
  neutral,
}

/// Immutable foreground, background, and border colors for a [StatusTone].
@immutable
class StatusToneColors {
  /// Creates a clinical [StatusToneColors] triple.
  const StatusToneColors({
    required this.text,
    required this.fill,
    required this.border,
  });

  /// Foreground text and icon color.
  final Color text;

  /// Soft tinted container background color.
  final Color fill;

  /// 1 px hairline border color.
  final Color border;

  /// Linearly interpolates between two [StatusToneColors] sets.
  static StatusToneColors lerp(
    StatusToneColors a,
    StatusToneColors b,
    double t,
  ) {
    return StatusToneColors(
      text: Color.lerp(a.text, b.text, t)!,
      fill: Color.lerp(a.fill, b.fill, t)!,
      border: Color.lerp(a.border, b.border, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusToneColors &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          fill == other.fill &&
          border == other.border;

  @override
  int get hashCode => Object.hash(text, fill, border);
}

/// Exact design-system color constants separated into brand defaults and
/// immutable clinical tokens.
abstract final class AppColors {
  // Layer 1: Default white-label brand colors.
  static const Color defaultBrandPrimary = Color(0xFF0096D6);
  static const Color defaultBrandSecondary = Color(0xFF00A651);
  static const Color onBrand = Color(0xFFFFFFFF);

  // Layer 2: Fixed clinical surfaces & borders.
  static const Color canvas = Color(0xFFF6F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color inputBorder = Color(0xFFD1D5DB);

  // Layer 2: Fixed clinical text colors.
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textSubtle = Color(0xFF9CA3AF);
  static const Color textSecondaryDate = Color(0xFF6B7280);
  static const Color secondaryButtonText = Color(0xFF374151);

  // Layer 2: Fixed hover / pressed fills.
  static const Color hoverSecondary = Color(0xFFF9FAFB);
  static const Color hoverGhost = Color(0xFFF3F4F6);

  // Layer 2: Fixed clinical status tones.
  static const StatusToneColors success = StatusToneColors(
    text: Color(0xFF16A34A),
    fill: Color(0xFFF0FDF4),
    border: Color(0xFFBBF7D0),
  );
  static const StatusToneColors warning = StatusToneColors(
    text: Color(0xFFD97706),
    fill: Color(0xFFFFFBEB),
    border: Color(0xFFFDE68A),
  );
  static const StatusToneColors danger = StatusToneColors(
    text: Color(0xFFDC2626),
    fill: Color(0xFFFEF2F2),
    border: Color(0xFFFECACA),
  );
  static const StatusToneColors info = StatusToneColors(
    text: Color(0xFF2563EB),
    fill: Color(0xFFEFF6FF),
    border: Color(0xFFBFDBFE),
  );
  static const StatusToneColors neutral = StatusToneColors(
    text: Color(0xFF6B7280),
    fill: Color(0xFFF9FAFB),
    border: Color(0xFFE5E7EB),
  );

  // Layer 2: Payment gateway identity colors (used only on identity badges).
  static const Color esewa = Color(0xFF60BB46);
  static const Color khalti = Color(0xFF5C2D91);
  static const Color fonepay = Color(0xFFC8102E);

  // Layer 2: Modal scrim (#111827 at 35% alpha).
  static const Color scrim = Color(0x59111827);

  /// Derives a darker pressed shade for interactive brand controls.
  static Color darkenForPress(Color color) {
    final hsl = HSLColor.fromColor(color);
    final darkerLightness = (hsl.lightness - 0.08).clamp(0.10, 0.90);
    return hsl.withLightness(darkerLightness).toColor();
  }
}

/// Theme extension exposing white-label brand derivations alongside fixed
/// clinical tokens.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  /// Creates an [AppColorsExtension] with explicit token values.
  const AppColorsExtension({
    required this.brandPrimary,
    required this.brandPrimaryPressed,
    required this.brandPrimarySoft,
    required this.brandFocusRing,
    required this.brandSelectedTint,
    required this.brandSecondary,
    required this.brandSecondaryPressed,
    required this.brandSecondarySoft,
    required this.onBrand,
    required this.canvas,
    required this.surface,
    required this.border,
    required this.inputBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSubtle,
    required this.textSecondaryDate,
    required this.secondaryButtonText,
    required this.hoverSecondary,
    required this.hoverGhost,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.neutral,
    required this.esewa,
    required this.khalti,
    required this.fonepay,
    required this.scrim,
  });

  /// Builds the full token set from optional clinic [brandPrimary] and
  /// [brandSecondary] overrides while keeping Layer 2 clinical tokens fixed.
  factory AppColorsExtension.fromBrand({
    Color? brandPrimary,
    Color? brandSecondary,
  }) {
    final primary = brandPrimary ?? AppColors.defaultBrandPrimary;
    final secondary = brandSecondary ?? AppColors.defaultBrandSecondary;
    return AppColorsExtension(
      brandPrimary: primary,
      brandPrimaryPressed: AppColors.darkenForPress(primary),
      brandPrimarySoft: primary.withValues(alpha: 0.10),
      brandFocusRing: primary.withValues(alpha: 0.15),
      brandSelectedTint: primary.withValues(alpha: 0.10),
      brandSecondary: secondary,
      brandSecondaryPressed: AppColors.darkenForPress(secondary),
      brandSecondarySoft: secondary.withValues(alpha: 0.10),
      onBrand: AppColors.onBrand,
      canvas: AppColors.canvas,
      surface: AppColors.surface,
      border: AppColors.border,
      inputBorder: AppColors.inputBorder,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
      textSubtle: AppColors.textSubtle,
      textSecondaryDate: AppColors.textSecondaryDate,
      secondaryButtonText: AppColors.secondaryButtonText,
      hoverSecondary: AppColors.hoverSecondary,
      hoverGhost: AppColors.hoverGhost,
      success: AppColors.success,
      warning: AppColors.warning,
      danger: AppColors.danger,
      info: AppColors.info,
      neutral: AppColors.neutral,
      esewa: AppColors.esewa,
      khalti: AppColors.khalti,
      fonepay: AppColors.fonepay,
      scrim: AppColors.scrim,
    );
  }

  /// Primary white-label brand color (defaults to `#0096D6`).
  final Color brandPrimary;

  /// Darker shade of [brandPrimary] for pressed states.
  final Color brandPrimaryPressed;

  /// 10% alpha tint of [brandPrimary] for small tinted surfaces.
  final Color brandPrimarySoft;

  /// 15% alpha ring tint of [brandPrimary] for keyboard/input focus rings.
  final Color brandFocusRing;

  /// 10% alpha tint of [brandPrimary] for selected chips, tabs, and tiles.
  final Color brandSelectedTint;

  /// Secondary white-label brand color (defaults to `#00A651`).
  final Color brandSecondary;

  /// Darker shade of [brandSecondary] for pressed states.
  final Color brandSecondaryPressed;

  /// 10% alpha tint of [brandSecondary].
  final Color brandSecondarySoft;

  /// Foreground color rendered over solid brand fills.
  final Color onBrand;

  /// Scaffold / canvas background (`#F6F8FA`).
  final Color canvas;

  /// Card and sheet surface (`#FFFFFF`).
  final Color surface;

  /// 1 px hairline divider and card border (`#E5E7EB`).
  final Color border;

  /// 1 px border for inputs and secondary buttons (`#D1D5DB`).
  final Color inputBorder;

  /// High-emphasis primary text (`#111827`).
  final Color textPrimary;

  /// Supporting secondary text (`#4B5563`).
  final Color textSecondary;

  /// Subtle placeholder and disabled text (`#9CA3AF`).
  final Color textSubtle;

  /// Secondary AD-date label text (`#6B7280`).
  final Color textSecondaryDate;

  /// Secondary outlined button text (`#374151`).
  final Color secondaryButtonText;

  /// Pressed / hover fill for secondary surfaces (`#F9FAFB`).
  final Color hoverSecondary;

  /// Pressed / hover fill for ghost surfaces (`#F3F4F6`).
  final Color hoverGhost;

  /// Fixed clinical success palette.
  final StatusToneColors success;

  /// Fixed clinical warning palette.
  final StatusToneColors warning;

  /// Fixed clinical danger palette.
  final StatusToneColors danger;

  /// Fixed clinical info palette.
  final StatusToneColors info;

  /// Fixed clinical neutral palette.
  final StatusToneColors neutral;

  /// eSewa brand badge color (`#60BB46`).
  final Color esewa;

  /// Khalti brand badge color (`#5C2D91`).
  final Color khalti;

  /// Fonepay brand badge color (`#C8102E`).
  final Color fonepay;

  /// Modal barrier scrim (`#111827` at 35% alpha).
  final Color scrim;

  /// Returns the fixed clinical [StatusToneColors] for [tone].
  StatusToneColors status(StatusTone tone) {
    return switch (tone) {
      StatusTone.success => success,
      StatusTone.warning => warning,
      StatusTone.danger => danger,
      StatusTone.info => info,
      StatusTone.neutral => neutral,
    };
  }

  @override
  AppColorsExtension copyWith({
    Color? brandPrimary,
    Color? brandPrimaryPressed,
    Color? brandPrimarySoft,
    Color? brandFocusRing,
    Color? brandSelectedTint,
    Color? brandSecondary,
    Color? brandSecondaryPressed,
    Color? brandSecondarySoft,
    Color? onBrand,
    Color? canvas,
    Color? surface,
    Color? border,
    Color? inputBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSubtle,
    Color? textSecondaryDate,
    Color? secondaryButtonText,
    Color? hoverSecondary,
    Color? hoverGhost,
    StatusToneColors? success,
    StatusToneColors? warning,
    StatusToneColors? danger,
    StatusToneColors? info,
    StatusToneColors? neutral,
    Color? esewa,
    Color? khalti,
    Color? fonepay,
    Color? scrim,
  }) {
    return AppColorsExtension(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPrimaryPressed: brandPrimaryPressed ?? this.brandPrimaryPressed,
      brandPrimarySoft: brandPrimarySoft ?? this.brandPrimarySoft,
      brandFocusRing: brandFocusRing ?? this.brandFocusRing,
      brandSelectedTint: brandSelectedTint ?? this.brandSelectedTint,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandSecondaryPressed:
          brandSecondaryPressed ?? this.brandSecondaryPressed,
      brandSecondarySoft: brandSecondarySoft ?? this.brandSecondarySoft,
      onBrand: onBrand ?? this.onBrand,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSubtle: textSubtle ?? this.textSubtle,
      textSecondaryDate: textSecondaryDate ?? this.textSecondaryDate,
      secondaryButtonText: secondaryButtonText ?? this.secondaryButtonText,
      hoverSecondary: hoverSecondary ?? this.hoverSecondary,
      hoverGhost: hoverGhost ?? this.hoverGhost,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      neutral: neutral ?? this.neutral,
      esewa: esewa ?? this.esewa,
      khalti: khalti ?? this.khalti,
      fonepay: fonepay ?? this.fonepay,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandPrimaryPressed: Color.lerp(
        brandPrimaryPressed,
        other.brandPrimaryPressed,
        t,
      )!,
      brandPrimarySoft: Color.lerp(
        brandPrimarySoft,
        other.brandPrimarySoft,
        t,
      )!,
      brandFocusRing: Color.lerp(brandFocusRing, other.brandFocusRing, t)!,
      brandSelectedTint: Color.lerp(
        brandSelectedTint,
        other.brandSelectedTint,
        t,
      )!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandSecondaryPressed: Color.lerp(
        brandSecondaryPressed,
        other.brandSecondaryPressed,
        t,
      )!,
      brandSecondarySoft: Color.lerp(
        brandSecondarySoft,
        other.brandSecondarySoft,
        t,
      )!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      textSecondaryDate: Color.lerp(
        textSecondaryDate,
        other.textSecondaryDate,
        t,
      )!,
      secondaryButtonText: Color.lerp(
        secondaryButtonText,
        other.secondaryButtonText,
        t,
      )!,
      hoverSecondary: Color.lerp(hoverSecondary, other.hoverSecondary, t)!,
      hoverGhost: Color.lerp(hoverGhost, other.hoverGhost, t)!,
      success: StatusToneColors.lerp(success, other.success, t),
      warning: StatusToneColors.lerp(warning, other.warning, t),
      danger: StatusToneColors.lerp(danger, other.danger, t),
      info: StatusToneColors.lerp(info, other.info, t),
      neutral: StatusToneColors.lerp(neutral, other.neutral, t),
      esewa: Color.lerp(esewa, other.esewa, t)!,
      khalti: Color.lerp(khalti, other.khalti, t)!,
      fonepay: Color.lerp(fonepay, other.fonepay, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

/// Convenience accessor for [AppColorsExtension] from any [BuildContext].
extension AppColorsBuildContextX on BuildContext {
  /// Returns the active [AppColorsExtension], falling back to the default
  /// clinical & brand palette if the theme extension is absent.
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.fromBrand();
}
