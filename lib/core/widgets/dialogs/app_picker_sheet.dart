import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../inputs/app_search_field.dart';
import 'app_bottom_sheet.dart';

/// Selectable option item rendered inside [AppPickerSheet].
@immutable
class AppPickerOption<T> {
  /// Creates an [AppPickerOption].
  const AppPickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
    this.enabled = true,
  });

  /// Underlying typed value.
  final T value;

  /// Localized primary label.
  final String label;

  /// Optional supporting subtitle.
  final String? subtitle;

  /// Optional leading widget (e.g. avatar or icon).
  final Widget? leading;

  /// Whether this option can be selected.
  final bool enabled;
}

/// Generic single-select bottom sheet with optional instant search filtering.
class AppPickerSheet<T> extends StatefulWidget {
  /// Creates an [AppPickerSheet].
  const AppPickerSheet({
    required this.options,
    this.selectedValue,
    this.searchable = true,
    this.searchHint,
    this.emptyMessage,
    super.key,
  });

  /// Available options to select from.
  final List<AppPickerOption<T>> options;

  /// Currently selected option value, if any.
  final T? selectedValue;

  /// Displays a search field above the list when true.
  final bool searchable;

  /// Placeholder inside the search input.
  final String? searchHint;

  /// Message shown when filtering yields zero options.
  final String? emptyMessage;

  /// Opens an [AppPickerSheet] inside [AppBottomSheet] and returns the chosen
  /// option value, or `null` if dismissed.
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<AppPickerOption<T>> options,
    T? selectedValue,
    bool searchable = true,
    String? searchHint,
    String? emptyMessage,
    String? closeTooltip,
  }) {
    return AppBottomSheet.show<T>(
      context,
      title: title,
      showCloseButton: true,
      closeTooltip: closeTooltip,
      builder: (_) => AppPickerSheet<T>(
        options: options,
        selectedValue: selectedValue,
        searchable: searchable,
        searchHint: searchHint,
        emptyMessage: emptyMessage,
      ),
    );
  }

  @override
  State<AppPickerSheet<T>> createState() => _AppPickerSheetState<T>();
}

class _AppPickerSheetState<T> extends State<AppPickerSheet<T>> {
  String _query = '';

  List<AppPickerOption<T>> get _filteredOptions {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return widget.options;
    return widget.options.where((option) {
      final inLabel = option.label.toLowerCase().contains(trimmed);
      final inSub = option.subtitle?.toLowerCase().contains(trimmed) ?? false;
      return inLabel || inSub;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredOptions;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.searchable) ...<Widget>[
          AppSearchField(
            hintText: widget.searchHint,
            debounceDuration: const Duration(milliseconds: 120),
            onChanged: (value) => setState(() => _query = value),
            onSubmitted: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
            child: Text(
              widget.emptyMessage ?? '',
              textAlign: TextAlign.center,
              style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            ),
          )
        else
          ...filtered.map((option) {
            final isSelected = option.value == widget.selectedValue;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s4),
              child: Semantics(
                button: true,
                selected: isSelected,
                enabled: option.enabled,
                label: option.label,
                child: Material(
                  color: isSelected
                      ? colors.brandSelectedTint
                      : colors.surface.withValues(alpha: 0.0),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  child: InkWell(
                    onTap: option.enabled
                        ? () => Navigator.of(context).pop(option.value)
                        : null,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s12,
                          vertical: AppSpacing.s8,
                        ),
                        child: Row(
                          children: <Widget>[
                            if (option.leading != null) ...<Widget>[
                              option.leading!,
                              const SizedBox(width: AppSpacing.s12),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    option.label,
                                    style:
                                        (textTheme.bodyLarge ??
                                                const TextStyle())
                                            .copyWith(
                                              color: option.enabled
                                                  ? (isSelected
                                                        ? colors.brandPrimary
                                                        : colors.textPrimary)
                                                  : colors.textSubtle,
                                              fontWeight: isSelected
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                            ),
                                  ),
                                  if (option.subtitle != null &&
                                      option.subtitle!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Text(
                                      option.subtitle!,
                                      style:
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: option.enabled
                                                    ? colors.textSecondary
                                                    : colors.textSubtle,
                                              ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (isSelected) ...<Widget>[
                              const SizedBox(width: AppSpacing.s8),
                              Icon(
                                Icons.check_rounded,
                                size: AppSpacing.iconMd,
                                color: colors.brandPrimary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
