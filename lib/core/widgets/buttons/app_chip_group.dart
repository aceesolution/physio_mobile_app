import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Option item rendered inside an [AppChipGroup].
@immutable
class AppChipOption<T> {
  /// Creates an [AppChipOption].
  const AppChipOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// Typed option value.
  final T value;

  /// Localized chip label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether this individual chip can be toggled.
  final bool enabled;
}

/// Layout behavior for [AppChipGroup].
enum AppChipGroupLayout {
  /// Wraps chips onto multiple lines.
  wrap,

  /// Renders chips on a single horizontally scrollable strip.
  horizontalScroll,
}

/// Single- or multi-select pill filter chip group with 48 dp touch height.
class AppChipGroup<T> extends StatelessWidget {
  /// Creates a single-select [AppChipGroup].
  const AppChipGroup.single({
    required this.options,
    required T? selectedValue,
    required ValueChanged<T> onChanged,
    this.layout = AppChipGroupLayout.wrap,
    this.enabled = true,
    this.horizontalPadding = 0,
    super.key,
  }) : _isMulti = false,
       _selectedValue = selectedValue,
       _selectedValues = const <Never>{},
       _onSingleChanged = onChanged,
       _onMultiChanged = null;

  /// Creates a multi-select [AppChipGroup].
  const AppChipGroup.multi({
    required this.options,
    required Set<T> selectedValues,
    required ValueChanged<Set<T>> onChanged,
    this.layout = AppChipGroupLayout.wrap,
    this.enabled = true,
    this.horizontalPadding = 0,
    super.key,
  }) : _isMulti = true,
       _selectedValue = null,
       _selectedValues = selectedValues,
       _onSingleChanged = null,
       _onMultiChanged = onChanged;

  /// Available chip options.
  final List<AppChipOption<T>> options;

  /// Wrapping or horizontally scrollable presentation.
  final AppChipGroupLayout layout;

  /// Disables the entire group when false.
  final bool enabled;

  /// Optional horizontal padding used in scrollable mode.
  final double horizontalPadding;

  final bool _isMulti;
  final T? _selectedValue;
  final Set<T> _selectedValues;
  final ValueChanged<T>? _onSingleChanged;
  final ValueChanged<Set<T>>? _onMultiChanged;

  @override
  Widget build(BuildContext context) {
    final chips = options.map((option) {
      final isSelected = _isMulti
          ? _selectedValues.contains(option.value)
          : _selectedValue == option.value;
      final canTap = enabled && option.enabled;

      return _FilterPillChip(
        label: option.label,
        icon: option.icon,
        selected: isSelected,
        enabled: canTap,
        onTap: canTap ? () => _handleTap(option.value, isSelected) : null,
      );
    }).toList();

    if (layout == AppChipGroupLayout.horizontalScroll) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          children: List<Widget>.generate(chips.length, (index) {
            return Padding(
              padding: EdgeInsets.only(
                right: index < chips.length - 1 ? AppSpacing.s8 : 0,
              ),
              child: chips[index],
            );
          }),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: chips,
      ),
    );
  }

  void _handleTap(T value, bool isSelected) {
    if (_isMulti) {
      final next = Set<T>.from(_selectedValues);
      if (isSelected) {
        next.remove(value);
      } else {
        next.add(value);
      }
      _onMultiChanged?.call(next);
    } else {
      _onSingleChanged?.call(value);
    }
  }
}

class _FilterPillChip extends StatelessWidget {
  const _FilterPillChip({
    required this.label,
    required this.selected,
    required this.enabled,
    this.icon,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final background = !enabled
        ? colors.hoverSecondary
        : (selected ? colors.brandSelectedTint : colors.surface);
    final borderColor = !enabled
        ? colors.border
        : (selected ? colors.brandPrimary : colors.inputBorder);
    final foreground = !enabled
        ? colors.textSubtle
        : (selected ? colors.brandPrimary : colors.textSecondary);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouchTarget,
          minWidth: AppSpacing.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1.0,
          heightFactor: 1.0,
          child: Material(
            color: background,
            shape: const StadiumBorder(),
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (icon != null) ...<Widget>[
                      Icon(icon, size: AppSpacing.iconSm, color: foreground),
                      const SizedBox(width: AppSpacing.s4),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.labelMedium ?? const TextStyle())
                            .copyWith(color: foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
