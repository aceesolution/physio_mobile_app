import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Collapsible card section with title, optional completion tick, trailing
/// summary, and smooth height animation.
class AppExpandableSection extends StatefulWidget {
  /// Creates an [AppExpandableSection].
  const AppExpandableSection({
    required this.title,
    required this.child,
    this.summary,
    this.isCompleted = false,
    this.initiallyExpanded = false,
    this.isExpanded,
    this.onExpansionChanged,
    super.key,
  });

  /// Section title displayed in the tappable header.
  final String title;

  /// Body content revealed when expanded.
  final Widget child;

  /// Optional short summary displayed on the trailing side of the header.
  final String? summary;

  /// Displays a fixed clinical success tick beside [title] when true.
  final bool isCompleted;

  /// Initial open state when uncontrolled ([isExpanded] is null).
  final bool initiallyExpanded;

  /// Optional controlled expansion state.
  final bool? isExpanded;

  /// Called when the user toggles the header.
  final ValueChanged<bool>? onExpansionChanged;

  @override
  State<AppExpandableSection> createState() => _AppExpandableSectionState();
}

class _AppExpandableSectionState extends State<AppExpandableSection> {
  late bool _internalExpanded;

  bool get _expanded => widget.isExpanded ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = widget.initiallyExpanded;
  }

  void _toggle() {
    final next = !_expanded;
    if (widget.isExpanded == null) {
      setState(() => _internalExpanded = next);
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: colors.border),
        boxShadow: AppElevation.level1,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              button: true,
              expanded: _expanded,
              label: widget.title,
              child: InkWell(
                onTap: _toggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Row(
                      children: <Widget>[
                        if (widget.isCompleted) ...<Widget>[
                          Icon(
                            Icons.check_circle_rounded,
                            size: AppSpacing.iconMd,
                            color: colors.success.text,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                        ],
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.titleMedium ?? const TextStyle())
                                .copyWith(color: colors.textPrimary),
                          ),
                        ),
                        if (widget.summary != null &&
                            widget.summary!.isNotEmpty) ...<Widget>[
                          const SizedBox(width: AppSpacing.s8),
                          Flexible(
                            fit: FlexFit.loose,
                            child: Text(
                              widget.summary!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ),
                        ],
                        const SizedBox(width: AppSpacing.s8),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: AppSpacing.iconLg,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 180),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Divider(height: 1, thickness: 1, color: colors.border),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.s16),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
