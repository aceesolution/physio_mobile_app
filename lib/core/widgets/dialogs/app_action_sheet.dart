import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';
import 'app_bottom_sheet.dart';

/// Action descriptor displayed in an [AppActionSheet].
@immutable
class AppSheetAction<T> {
  /// Creates an [AppSheetAction].
  const AppSheetAction({
    required this.value,
    required this.label,
    this.icon,
    this.isDestructive = false,
    this.enabled = true,
  });

  /// Typed result returned when this action is tapped.
  final T value;

  /// Localized action label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Renders the action in clinical danger red when true.
  final bool isDestructive;

  /// Enables tapping this item when true.
  final bool enabled;
}

/// Bottom action list returning the chosen [AppSheetAction.value], or `null`
/// if dismissed.
class AppActionSheet<T> extends StatelessWidget {
  /// Creates an [AppActionSheet].
  const AppActionSheet({required this.actions, this.cancelLabel, super.key});

  /// Ordered actions shown in the sheet.
  final List<AppSheetAction<T>> actions;

  /// Optional localized cancel button label shown below the action list.
  final String? cancelLabel;

  /// Presents an [AppActionSheet] inside an [AppBottomSheet] and returns the
  /// selected action value, or `null` if cancelled/dismissed.
  static Future<T?> show<T>(
    BuildContext context, {
    required List<AppSheetAction<T>> actions,
    String? title,
    String? cancelLabel,
  }) {
    return AppBottomSheet.show<T>(
      context,
      title: title,
      builder: (_) =>
          AppActionSheet<T>(actions: actions, cancelLabel: cancelLabel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ...actions.map((action) {
          final Color fg = !action.enabled
              ? colors.textSubtle
              : (action.isDestructive
                    ? colors.danger.text
                    : colors.textPrimary);

          return Semantics(
            button: true,
            enabled: action.enabled,
            label: action.label,
            child: InkWell(
              onTap: action.enabled
                  ? () => Navigator.of(context).pop(action.value)
                  : null,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s12,
                  ),
                  child: Row(
                    children: <Widget>[
                      if (action.icon != null) ...<Widget>[
                        Icon(action.icon, size: AppSpacing.iconMd, color: fg),
                        const SizedBox(width: AppSpacing.s12),
                      ],
                      Expanded(
                        child: Text(
                          action.label,
                          style: (textTheme.bodyLarge ?? const TextStyle())
                              .copyWith(color: fg, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (cancelLabel != null && cancelLabel!.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.s12),
          AppButton(
            label: cancelLabel!,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ],
    );
  }
}
