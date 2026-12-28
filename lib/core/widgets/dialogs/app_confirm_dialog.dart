import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Confirmation modal dialog with a centered icon badge, smooth fade/scale
/// entrance, optional backdrop blur, and adaptive button stacking.
class AppConfirmDialog extends StatelessWidget {
  const AppConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.icon,
    this.isDestructive = false,
    this.enableBlur = true,
    super.key,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData? icon;
  final bool isDestructive;
  final bool enableBlur;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    IconData? icon,
    bool isDestructive = false,
    bool enableBlur = true,
    bool barrierDismissible = true,
  }) async {
    final colors = context.appColors;
    final result = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: colors.scrim,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return AppConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          icon: icon,
          isDestructive: isDestructive,
          enableBlur: enableBlur,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final tone = isDestructive ? colors.danger : colors.info;
    final resolvedIcon =
        icon ??
        (isDestructive
            ? Icons.warning_amber_rounded
            : Icons.info_outline_rounded);

    final dialogCard = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s24,
              AppSpacing.s24,
              AppSpacing.s20,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.border),
              boxShadow: AppElevation.level3,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tone.fill,
                        border: Border.all(color: tone.border),
                      ),
                      alignment: Alignment.center,
                      child: Icon(resolvedIcon, size: 24, color: tone.text),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: (textTheme.headlineSmall ?? const TextStyle())
                        .copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final stackVertically =
                          constraints.maxWidth < 240 ||
                          confirmLabel.length > 14 ||
                          cancelLabel.length > 14 ||
                          textScale > 1.15;

                      final cancelBtn = AppButton(
                        label: cancelLabel,
                        variant: AppButtonVariant.secondary,
                        isFullWidth: true,
                        onPressed: () => Navigator.of(context).pop(false),
                      );
                      final confirmBtn = AppButton(
                        label: confirmLabel,
                        variant: isDestructive
                            ? AppButtonVariant.danger
                            : AppButtonVariant.primary,
                        isFullWidth: true,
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
                          const SizedBox(width: 10),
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
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: insetDialog,
    );
  }
}
