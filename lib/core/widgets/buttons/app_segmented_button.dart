import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Option model for [AppSegmentedButton].
@immutable
class AppSegmentOption<T> {
  /// Creates an [AppSegmentOption].
  const AppSegmentOption({required this.value, required this.label, this.icon});

  /// Underlying typed value for this segment.
  final T value;

  /// Localized visible label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;
}

/// Minimal flat track-based segmented selector with a smooth sliding active
/// thumb (matching the Day Book top slider).
///
/// When [isScrollable] is `false` (default), segments share equal width and the
/// elevated active pill glides horizontally using [AnimatedAlign].
/// When [isScrollable] is `true`, segments size to content and scroll
/// horizontally while preserving the exact same Day Book track and thumb style.
class AppSegmentedButton<T> extends StatelessWidget {
  /// Creates an [AppSegmentedButton].
  const AppSegmentedButton({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.enabled = true,
    this.isScrollable = false,
    super.key,
  });

  /// Available choices rendered evenly (or scrollably when [isScrollable]).
  final List<AppSegmentOption<T>> options;

  /// Currently active option value.
  final T selectedValue;

  /// Called with the tapped option's value.
  final ValueChanged<T> onChanged;

  /// Whether user selection is enabled.
  final bool enabled;

  /// Lets segments scroll horizontally on narrow viewports or high tab counts.
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    if (options.isEmpty) {
      return const SizedBox.shrink();
    }

    final trackDecoration = BoxDecoration(
      color: colors.hoverSecondary,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: colors.border),
    );

    if (isScrollable) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedWidth = constraints.hasBoundedWidth &&
              constraints.maxWidth.isFinite;
          return Container(
            width: hasBoundedWidth ? constraints.maxWidth : null,
            padding: const EdgeInsets.all(4),
            decoration: trackDecoration,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: hasBoundedWidth
                      ? (constraints.maxWidth - 10).clamp(0.0, double.infinity)
                      : 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List<Widget>.generate(options.length, (index) {
                    final option = options[index];
                    final isSelected = option.value == selectedValue;
                    final foreground = !enabled
                        ? colors.textSubtle
                        : (isSelected
                              ? colors.textPrimary
                              : colors.textSecondary);

                    return Semantics(
                      button: true,
                      selected: isSelected,
                      enabled: enabled,
                      label: option.label,
                      child: Material(
                        type: MaterialType.transparency,
                        borderRadius: BorderRadius.circular(9),
                        child: InkWell(
                          onTap: enabled ? () => onChanged(option.value) : null,
                          borderRadius: BorderRadius.circular(9),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.compactButtonVisualHeight,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s12,
                              vertical: AppSpacing.s8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (enabled
                                        ? colors.surface
                                        : colors.hoverGhost)
                                  : colors.surface.withValues(alpha: 0.0),
                              borderRadius: BorderRadius.circular(9),
                              border: isSelected && enabled
                                  ? Border.all(color: colors.border)
                                  : null,
                              boxShadow: isSelected && enabled
                                  ? AppElevation.level1
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (option.icon != null) ...<Widget>[
                                  Icon(
                                    option.icon,
                                    size: AppSpacing.iconSm,
                                    color: isSelected && enabled
                                        ? colors.brandPrimary
                                        : foreground,
                                  ),
                                  const SizedBox(width: AppSpacing.s4),
                                ],
                                Text(
                                  option.label,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style:
                                      (textTheme.labelMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: foreground,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            letterSpacing: -0.1,
                                          ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          );
        },
      );
    }

    final selectedIndex = options.indexWhere((o) => o.value == selectedValue);
    final hasSelection = selectedIndex >= 0;
    final alignX = options.length <= 1 || !hasSelection
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (options.length - 1));

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: trackDecoration,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumbWidth = constraints.maxWidth / options.length;
          return Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              if (hasSelection)
                Positioned.fill(
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(alignX, 0),
                    child: Container(
                      width: thumbWidth,
                      decoration: BoxDecoration(
                        color: enabled ? colors.surface : colors.hoverGhost,
                        borderRadius: BorderRadius.circular(9),
                        border: enabled
                            ? Border.all(color: colors.border)
                            : null,
                        boxShadow: enabled ? AppElevation.level1 : null,
                      ),
                    ),
                  ),
                ),
              Row(
                children: List<Widget>.generate(options.length, (index) {
                  final option = options[index];
                  final isSelected = option.value == selectedValue;
                  final foreground = !enabled
                      ? colors.textSubtle
                      : (isSelected
                            ? colors.textPrimary
                            : colors.textSecondary);

                  return Expanded(
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      enabled: enabled,
                      label: option.label,
                      child: Material(
                        type: MaterialType.transparency,
                        borderRadius: BorderRadius.circular(9),
                        child: InkWell(
                          onTap: enabled ? () => onChanged(option.value) : null,
                          borderRadius: BorderRadius.circular(9),
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: AppSpacing.compactButtonVisualHeight,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s8,
                              vertical: AppSpacing.s8,
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (option.icon != null) ...<Widget>[
                                  Icon(
                                    option.icon,
                                    size: AppSpacing.iconSm,
                                    color: isSelected && enabled
                                        ? colors.brandPrimary
                                        : foreground,
                                  ),
                                  const SizedBox(width: AppSpacing.s4),
                                ],
                                Flexible(
                                  child: Text(
                                    option.label,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        (textTheme.labelMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              color: foreground,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              letterSpacing: -0.1,
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
