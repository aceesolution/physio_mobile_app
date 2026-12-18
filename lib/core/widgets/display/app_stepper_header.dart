import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Completion status of an assessment step in [AppStepperHeader].
enum AppStepState {
  /// Step has already been completed.
  completed,

  /// Step is currently active.
  current,

  /// Step has not yet been reached.
  upcoming,
}

/// Step descriptor rendered inside [AppStepperHeader].
@immutable
class AppStepItem {
  /// Creates an [AppStepItem].
  const AppStepItem({
    required this.label,
    this.state = AppStepState.upcoming,
    this.enabled = true,
  });

  /// Localized step title.
  final String label;

  /// Completion state controlling visual styling.
  final AppStepState state;

  /// Whether tapping this step is enabled.
  final bool enabled;
}

/// Horizontally scrollable step indicator for multi-section clinical forms.
class AppStepperHeader extends StatelessWidget {
  /// Creates an [AppStepperHeader].
  const AppStepperHeader({
    required this.steps,
    this.onStepTap,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.pageMargin,
      vertical: AppSpacing.s8,
    ),
    super.key,
  });

  /// Ordered steps rendered left to right.
  final List<AppStepItem> steps;

  /// Called with the zero-based step index when a step is tapped.
  final ValueChanged<int>? onStepTap;

  /// Outer padding around the horizontal strip.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: List<Widget>.generate(steps.length, (index) {
          final step = steps[index];
          final isCurrent = step.state == AppStepState.current;
          final isCompleted = step.state == AppStepState.completed;
          final canTap = onStepTap != null && step.enabled;

          final Color bgColor = switch (step.state) {
            AppStepState.current => colors.brandPrimarySoft,
            AppStepState.completed => colors.success.fill,
            AppStepState.upcoming => colors.surface,
          };
          final Color borderColor = switch (step.state) {
            AppStepState.current => colors.brandPrimary,
            AppStepState.completed => colors.success.border,
            AppStepState.upcoming => colors.border,
          };
          final Color fgColor = switch (step.state) {
            AppStepState.current => colors.brandPrimary,
            AppStepState.completed => colors.success.text,
            AppStepState.upcoming => colors.textSecondary,
          };

          return Padding(
            padding: EdgeInsets.only(
              right: index < steps.length - 1 ? AppSpacing.s8 : 0,
            ),
            child: Semantics(
              button: canTap,
              selected: isCurrent,
              enabled: canTap,
              label: step.label,
              child: Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: InkWell(
                  onTap: canTap ? () => onStepTap!(index) : null,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                      minWidth: AppSpacing.minTouchTarget,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        border: Border.all(
                          color: borderColor,
                          width: isCurrent ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (isCompleted)
                            Icon(
                              Icons.check_circle_rounded,
                              size: AppSpacing.iconSm,
                              color: fgColor,
                            )
                          else
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCurrent
                                    ? colors.brandPrimary
                                    : colors.hoverGhost,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${index + 1}',
                                style: AppTextStyles.tabular(
                                  (textTheme.labelSmall ?? const TextStyle())
                                      .copyWith(
                                        color: isCurrent
                                            ? colors.onBrand
                                            : colors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ),
                          const SizedBox(width: AppSpacing.s8),
                          Text(
                            step.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  color: fgColor,
                                  fontWeight: isCurrent
                                      ? FontWeight.w600
                                      : FontWeight.w500,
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
        }),
      ),
    );
  }
}
