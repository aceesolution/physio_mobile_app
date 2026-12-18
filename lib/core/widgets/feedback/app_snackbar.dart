import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Floating snackbar helpers styled with fixed clinical tones and elevated
/// above bottom action bars.
abstract final class AppSnackbar {
  /// Displays a success snackbar.
  static void success(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    double bottomOffset = AppSpacing.s16,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      message: message,
      tone: StatusTone.success,
      icon: Icons.check_circle_outline_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  /// Displays an error snackbar.
  static void error(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    double bottomOffset = AppSpacing.s16,
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message: message,
      tone: StatusTone.danger,
      icon: Icons.error_outline_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  /// Displays an informational snackbar.
  static void info(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    double bottomOffset = AppSpacing.s16,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      message: message,
      tone: StatusTone.info,
      icon: Icons.info_outline_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  /// Displays a warning snackbar.
  static void warning(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    double bottomOffset = AppSpacing.s16,
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      message: message,
      tone: StatusTone.warning,
      icon: Icons.warning_amber_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required StatusTone tone,
    required IconData icon,
    required double bottomOffset,
    required Duration duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final colors = context.appColors;
    final toneColors = colors.status(tone);
    final textTheme = Theme.of(context).textTheme;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: duration,
          backgroundColor: colors.surface,
          elevation: 4,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            0,
            AppSpacing.pageMargin,
            bottomOffset,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            side: BorderSide(color: toneColors.border, width: 1.5),
          ),
          content: Row(
            children: <Widget>[
              Icon(icon, size: AppSpacing.iconMd, color: toneColors.text),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  message,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                TextButton(
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    onAction();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: toneColors.text,
                    minimumSize: const Size(
                      AppSpacing.minTouchTarget,
                      AppSpacing.minTouchTarget,
                    ),
                  ),
                  child: Text(actionLabel),
                ),
              ],
            ],
          ),
        ),
      );
  }
}
