import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

/// Keyboard- and SafeArea-aware modal bottom sheet shell capped at 90% of the
/// viewport height with a drag handle and optional header title.
class AppBottomSheet extends StatelessWidget {
  /// Creates an [AppBottomSheet].
  const AppBottomSheet({
    required this.child,
    this.title,
    this.trailing,
    this.closeTooltip,
    this.showCloseButton = false,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      0,
      AppSpacing.pageMargin,
      AppSpacing.s16,
    ),
    super.key,
  });

  /// Scrollable or flexible sheet body.
  final Widget child;

  /// Optional title displayed in the sheet header.
  final String? title;

  /// Optional trailing action in the header.
  final Widget? trailing;

  /// Tooltip for the close button when [showCloseButton] is true.
  final String? closeTooltip;

  /// Displays a 48x48 close icon button on the top-right when true.
  final bool showCloseButton;

  /// Content padding applied around [child].
  final EdgeInsetsGeometry padding;

  /// Presents [AppBottomSheet] as a modal sheet and returns its result.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    Widget? trailing,
    String? closeTooltip,
    bool showCloseButton = false,
    bool isDismissible = true,
    bool enableDrag = true,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(
      AppSpacing.pageMargin,
      0,
      AppSpacing.pageMargin,
      AppSpacing.s16,
    ),
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusSheet),
        ),
      ),
      builder: (sheetContext) => AppBottomSheet(
        title: title,
        trailing: trailing,
        closeTooltip: closeTooltip,
        showCloseButton: showCloseButton,
        padding: padding,
        child: builder(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.90;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
          boxShadow: AppElevation.level3,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpacing.s8),
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.inputBorder,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                  ),
                ),
                if (title != null ||
                    trailing != null ||
                    showCloseButton) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.s8,
                      AppSpacing.s8,
                      AppSpacing.s8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: title != null
                              ? Text(
                                  title!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      (textTheme.headlineSmall ??
                                              const TextStyle())
                                          .copyWith(color: colors.textPrimary),
                                )
                              : const SizedBox.shrink(),
                        ),
                        ?trailing,
                        if (showCloseButton)
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: closeTooltip,
                            constraints: const BoxConstraints(
                              minWidth: AppSpacing.minTouchTarget,
                              minHeight: AppSpacing.minTouchTarget,
                            ),
                            icon: Icon(
                              Icons.close_rounded,
                              size: AppSpacing.iconMd,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: colors.border),
                ],
                const SizedBox(height: AppSpacing.s12),
                Flexible(
                  child: SingleChildScrollView(padding: padding, child: child),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
