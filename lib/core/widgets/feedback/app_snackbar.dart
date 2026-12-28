import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Floating toast-style snackbar helpers using flat clinical icon badges and
/// clean hairline framing.
abstract final class AppSnackbar {
  /// Displays a success toast.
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
      icon: Icons.check_rounded,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  /// Displays an error toast.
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

  /// Displays an informational toast.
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

  /// Displays a warning toast.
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
          dismissDirection: DismissDirection.horizontal,
          duration: duration,
          backgroundColor: colors.surface,
          elevation: 6,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            0,
            AppSpacing.pageMargin,
            bottomOffset,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colors.border),
          ),
          content: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: toneColors.fill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: toneColors.border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: toneColors.text),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  message,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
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
                    backgroundColor: toneColors.fill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: const Size(AppSpacing.minTouchTarget, 36),
                  ),
                  child: Text(
                    actionLabel,
                    style: (textTheme.labelMedium ?? const TextStyle())
                        .copyWith(
                          color: toneColors.text,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
  }
}
