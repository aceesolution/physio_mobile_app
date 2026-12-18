import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Centered clinical error state with icon, localized title/message, and
/// optional retry action.
class ErrorView extends StatelessWidget {
  /// Creates an [ErrorView].
  const ErrorView({
    required this.title,
    this.message,
    this.retryLabel,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
    super.key,
  });

  /// Primary localized error title.
  final String title;

  /// Optional localized error details.
  final String? message;

  /// Localized retry button label (shown alongside [onRetry]).
  final String? retryLabel;

  /// Callback invoked when the retry button is pressed.
  final VoidCallback? onRetry;

  /// Error icon displayed inside a danger-tinted circle.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.danger.fill,
                  border: Border.all(color: colors.danger.border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 28, color: colors.danger.text),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (message != null && message!.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
              if (retryLabel != null && onRetry != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s20),
                AppButton(
                  label: retryLabel!,
                  onPressed: onRetry,
                  variant: AppButtonVariant.secondary,
                  leadingIcon: Icons.refresh_rounded,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
