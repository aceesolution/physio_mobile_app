import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';

/// Centered empty-state view with icon, localized title, optional message, and
/// optional action button.
class EmptyState extends StatelessWidget {
  /// Creates an [EmptyState].
  const EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Illustrative icon shown inside a soft neutral circle.
  final IconData icon;

  /// Primary localized empty-state headline.
  final String title;

  /// Optional supporting explanation.
  final String? message;

  /// Optional CTA button label.
  final String? actionLabel;

  /// Callback invoked when [actionLabel] is tapped.
  final VoidCallback? onAction;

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
                  color: colors.hoverGhost,
                  border: Border.all(color: colors.border),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 28, color: colors.textSecondary),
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
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s20),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: AppButtonVariant.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
