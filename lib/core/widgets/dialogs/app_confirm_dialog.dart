import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Confirmation modal dialog with clinical styling, optional backdrop blur,
/// and adaptive button stacking on narrow screens or long labels.
class AppConfirmDialog extends StatelessWidget {
  /// Creates an [AppConfirmDialog].
  const AppConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.isDestructive = false,
    this.enableBlur = true,
    super.key,
  });

  /// Primary dialog headline.
  final String title;

  /// Supporting explanation text.
  final String message;

  /// Positive / destructive action button label.
  final String confirmLabel;

  /// Dismiss / cancel button label.
  final String cancelLabel;

  /// Renders the confirm action using [AppButtonVariant.danger] when true.
  final bool isDestructive;

  /// Applies a subtle 4 px blur behind the modal barrier when true.
  final bool enableBlur;

  /// Presents an [AppConfirmDialog] and returns `true` if confirmed or `false`
  /// if cancelled/dismissed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool isDestructive = false,
    bool enableBlur = true,
    bool barrierDismissible = true,
  }) async {
    final colors = context.appColors;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: colors.scrim,
      builder: (_) => AppConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        enableBlur: enableBlur,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final dialogCard = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          clipBehavior: Clip.antiAlias,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.s20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: colors.border),
              boxShadow: AppElevation.level3,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    title,
                    style: (textTheme.headlineSmall ?? const TextStyle())
                        .copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    message,
                    style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final stackVertically =
                          constraints.maxWidth < 260 ||
                          confirmLabel.length > 14 ||
                          cancelLabel.length > 14 ||
                          textScale > 1.15;

                      final cancelBtn = AppButton(
                        label: cancelLabel,
                        variant: AppButtonVariant.secondary,
                        isFullWidth: stackVertically,
                        onPressed: () => Navigator.of(context).pop(false),
                      );
                      final confirmBtn = AppButton(
                        label: confirmLabel,
                        variant: isDestructive
                            ? AppButtonVariant.danger
                            : AppButtonVariant.primary,
                        isFullWidth: stackVertically,
                        onPressed: () => Navigator.of(context).pop(true),
                      );

                      if (stackVertically) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            confirmBtn,
                            const SizedBox(height: AppSpacing.s8),
                            cancelBtn,
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          Expanded(child: cancelBtn),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(child: confirmBtn),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final insetDialog = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: dialogCard,
      ),
    );

    if (!enableBlur) return insetDialog;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: insetDialog,
    );
  }
}
