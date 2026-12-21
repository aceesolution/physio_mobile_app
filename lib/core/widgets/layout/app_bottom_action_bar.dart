import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Sticky bottom action bar supporting one or two thumb-friendly buttons
/// above the gesture bar and keyboard insets.
class AppBottomActionBar extends StatelessWidget {
  /// Creates an [AppBottomActionBar].
  const AppBottomActionBar({
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryVariant = AppButtonVariant.primary,
    this.isPrimaryLoading = false,
    this.isPrimaryEnabled = true,
    this.secondaryLabel,
    this.onSecondary,
    this.isSecondaryLoading = false,
    this.isSecondaryEnabled = true,
    this.respectKeyboardInsets = true,
    this.header,
    super.key,
  });

  /// Primary action button label (e.g. `"Issue bill"`).
  final String primaryLabel;

  /// Callback for the primary button.
  final VoidCallback? onPrimary;

  /// Variant for the primary button (defaults to [AppButtonVariant.primary]).
  final AppButtonVariant primaryVariant;

  /// Shows a spinner and disables taps on the primary button when true.
  final bool isPrimaryLoading;

  /// Enables the primary button when true.
  final bool isPrimaryEnabled;

  /// Optional secondary button label placed beside (or below) the primary CTA.
  final String? secondaryLabel;

  /// Callback for the secondary button.
  final VoidCallback? onSecondary;

  /// Shows a spinner on the secondary button when true.
  final bool isSecondaryLoading;

  /// Enables the secondary button when true.
  final bool isSecondaryEnabled;

  /// Adds bottom keyboard view-inset padding when used directly inside a
  /// `bottomNavigationBar` slot.
  final bool respectKeyboardInsets;

  /// Optional summary widget rendered above the button row (e.g. booking slot
  /// or invoice total summary).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final viewInsetsBottom = respectKeyboardInsets
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final hasSecondary = secondaryLabel != null && secondaryLabel!.isNotEmpty;

    final buttons = hasSecondary
        ? LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stackVertically =
                  constraints.maxWidth < 290 ||
                  (textScale > 1.2 &&
                      (primaryLabel.length + secondaryLabel!.length) > 24);

              final secondaryButton = AppButton(
                label: secondaryLabel!,
                variant: AppButtonVariant.secondary,
                isLoading: isSecondaryLoading,
                isFullWidth: true,
                onPressed: isSecondaryEnabled ? onSecondary : null,
              );
              final primaryButton = AppButton(
                label: primaryLabel,
                variant: primaryVariant,
                isLoading: isPrimaryLoading,
                isFullWidth: true,
                onPressed: isPrimaryEnabled ? onPrimary : null,
              );

              if (stackVertically) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    primaryButton,
                    const SizedBox(height: AppSpacing.s8),
                    secondaryButton,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: secondaryButton),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: primaryButton),
                ],
              );
            },
          )
        : AppButton(
            label: primaryLabel,
            variant: primaryVariant,
            isLoading: isPrimaryLoading,
            isFullWidth: true,
            onPressed: isPrimaryEnabled ? onPrimary : null,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s12,
            AppSpacing.pageMargin,
            AppSpacing.s12 + viewInsetsBottom,
          ),
          child: header == null
              ? buttons
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    header!,
                    const SizedBox(height: AppSpacing.s8),
                    buttons,
                  ],
                ),
        ),
      ),
    );
  }
}
