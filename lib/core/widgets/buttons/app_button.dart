import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Visual hierarchy variants for [AppButton].
enum AppButtonVariant {
  /// Solid brand primary fill with white foreground.
  primary,

  /// White surface with `#D1D5DB` border and `#374151` label.
  secondary,

  /// Transparent background with subtle hover/press fill (`#F3F4F6`).
  tertiary,

  /// Solid clinical danger fill (`#DC2626`) for destructive confirmation.
  danger,

  /// White surface with danger border and danger foreground.
  dangerOutline,

  /// Soft clinical warning fill with warning border and foreground.
  warningOutline,
}

/// Vertical size presets for [AppButton].
enum AppButtonSize {
  /// 48 dp visual and hit height.
  regular,

  /// 40 dp visual height wrapped inside a 48 dp minimum touch target.
  compact,
}

/// Primary design-system action button supporting brand, clinical, and
/// loading states with a guaranteed 48x48 dp minimum touch target.
class AppButton extends StatefulWidget {
  /// Creates an [AppButton].
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.semanticLabel,
    super.key,
  });

  /// Button text label (passed by caller for localization).
  final String label;

  /// Callback invoked on tap; `null` renders the disabled state.
  final VoidCallback? onPressed;

  /// Visual variant controlling surface, border, and foreground colors.
  final AppButtonVariant variant;

  /// Size preset; [AppButtonSize.compact] keeps a 48 dp tap target.
  final AppButtonSize size;

  /// Optional icon rendered before [label].
  final IconData? leadingIcon;

  /// Optional icon rendered after [label].
  final IconData? trailingIcon;

  /// Shows a spinner, disables taps, and preserves the button's width.
  final bool isLoading;

  /// Expands horizontally to fill available width when true.
  final bool isFullWidth;

  /// Optional override for screen-reader semantics.
  final String? semanticLabel;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isFocused = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isEnabled = widget.onPressed != null && !widget.isLoading;
    final canInteract = widget.onPressed != null;

    final palette = _resolvePalette(colors, isEnabled: canInteract);
    final visualMinHeight = widget.size == AppButtonSize.compact
        ? AppSpacing.compactButtonVisualHeight
        : AppSpacing.buttonHeight;
    final horizontalPadding = widget.size == AppButtonSize.compact
        ? AppSpacing.s12
        : AppSpacing.s16;

    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      fontSize: widget.size == AppButtonSize.compact ? 14 : 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      color: palette.foreground,
    );

    final content = Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Opacity(
          opacity: widget.isLoading ? 0 : 1,
          child: Row(
            mainAxisSize: widget.isFullWidth
                ? MainAxisSize.max
                : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (widget.leadingIcon != null) ...<Widget>[
                Icon(
                  widget.leadingIcon,
                  size: AppSpacing.iconMd,
                  color: palette.foreground,
                ),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: labelStyle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.trailingIcon != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                Icon(
                  widget.trailingIcon,
                  size: AppSpacing.iconMd,
                  color: palette.foreground,
                ),
              ],
            ],
          ),
        ),
        if (widget.isLoading)
          SizedBox.square(
            dimension: AppSpacing.iconMd,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(palette.foreground),
            ),
          ),
      ],
    );

    final background = _isPressed && isEnabled
        ? palette.pressedBackground
        : palette.background;

    final hasSubtleElevation =
        isEnabled &&
        !_isPressed &&
        (widget.variant == AppButtonVariant.primary ||
            widget.variant == AppButtonVariant.danger);

    final buttonVisual = AnimatedScale(
      scale: _isPressed && isEnabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        constraints: BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: visualMinHeight,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          border: palette.borderColor != null
              ? Border.all(
                  color: _isFocused
                      ? colors.brandPrimary
                      : palette.borderColor!,
                  width: _isFocused ? 1.5 : 1,
                )
              : (_isFocused
                    ? Border.all(color: colors.brandPrimary, width: 1.5)
                    : null),
          boxShadow: _isFocused
              ? <BoxShadow>[
                  BoxShadow(
                    color: colors.brandFocusRing,
                    blurRadius: 0,
                    spreadRadius: 3,
                  ),
                ]
              : (hasSubtleElevation ? AppElevation.level1 : null),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: isEnabled ? widget.onPressed : null,
            onHighlightChanged: (value) {
              if (_isPressed != value) {
                setState(() => _isPressed = value);
              }
            },
            onFocusChange: (value) {
              if (_isFocused != value) {
                setState(() => _isFocused = value);
              }
            },
            borderRadius: BorderRadius.circular(10),
            splashColor: palette.splashColor,
            highlightColor: palette.pressedBackground.withValues(alpha: 0.4),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppSpacing.s8,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );

    final hitBox = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: AppSpacing.minTouchTarget,
        minWidth: widget.isFullWidth
            ? double.infinity
            : AppSpacing.minTouchTarget,
      ),
      child: Center(
        widthFactor: widget.isFullWidth ? null : 1.0,
        heightFactor: 1.0,
        child: widget.isFullWidth
            ? SizedBox(width: double.infinity, child: buttonVisual)
            : buttonVisual,
      ),
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel ?? widget.label,
      child: hitBox,
    );
  }

  _ButtonPalette _resolvePalette(
    AppColorsExtension colors, {
    required bool isEnabled,
  }) {
    if (!isEnabled) {
      return switch (widget.variant) {
        AppButtonVariant.primary || AppButtonVariant.danger => _ButtonPalette(
          background: colors.border,
          pressedBackground: colors.border,
          foreground: colors.textSubtle,
          splashColor: colors.border,
        ),
        AppButtonVariant.secondary ||
        AppButtonVariant.dangerOutline ||
        AppButtonVariant.warningOutline => _ButtonPalette(
          background: colors.hoverSecondary,
          pressedBackground: colors.hoverSecondary,
          foreground: colors.textSubtle,
          borderColor: colors.border,
          splashColor: colors.hoverSecondary,
        ),
        AppButtonVariant.tertiary => _ButtonPalette(
          background: colors.surface.withValues(alpha: 0.0),
          pressedBackground: colors.surface.withValues(alpha: 0.0),
          foreground: colors.textSubtle,
          splashColor: colors.hoverGhost,
        ),
      };
    }

    return switch (widget.variant) {
      AppButtonVariant.primary => _ButtonPalette(
        background: colors.brandPrimary,
        pressedBackground: colors.brandPrimaryPressed,
        foreground: colors.onBrand,
        splashColor: colors.onBrand.withValues(alpha: 0.16),
      ),
      AppButtonVariant.secondary => _ButtonPalette(
        background: colors.surface,
        pressedBackground: colors.hoverSecondary,
        foreground: colors.secondaryButtonText,
        borderColor: colors.inputBorder,
        splashColor: colors.hoverGhost,
      ),
      AppButtonVariant.tertiary => _ButtonPalette(
        background: colors.surface.withValues(alpha: 0.0),
        pressedBackground: colors.hoverGhost,
        foreground: colors.textSecondary,
        splashColor: colors.hoverGhost,
      ),
      AppButtonVariant.danger => _ButtonPalette(
        background: colors.danger.text,
        pressedBackground: Color.lerp(
          colors.danger.text,
          colors.textPrimary,
          0.16,
        )!,
        foreground: colors.onBrand,
        splashColor: colors.onBrand.withValues(alpha: 0.16),
      ),
      AppButtonVariant.dangerOutline => _ButtonPalette(
        background: colors.surface,
        pressedBackground: colors.danger.fill,
        foreground: colors.danger.text,
        borderColor: colors.danger.border,
        splashColor: colors.danger.fill,
      ),
      AppButtonVariant.warningOutline => _ButtonPalette(
        background: colors.warning.fill,
        pressedBackground: Color.lerp(
          colors.warning.fill,
          colors.warning.border,
          0.45,
        )!,
        foreground: colors.warning.text,
        borderColor: colors.warning.border,
        splashColor: colors.warning.border.withValues(alpha: 0.4),
      ),
    };
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.background,
    required this.pressedBackground,
    required this.foreground,
    required this.splashColor,
    this.borderColor,
  });

  final Color background;
  final Color pressedBackground;
  final Color foreground;
  final Color splashColor;
  final Color? borderColor;
}
