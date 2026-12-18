import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../config/app_system_ui.dart';

/// Flat 56 dp clinical top app bar with a 1 px bottom hairline border and
/// optional subtitle and bottom widget (e.g. [AppTabBar]).
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates an [AppAppBar].
  const AppAppBar({
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.bottom,
    this.centerTitle = false,
    this.automaticallyImplyLeading = true,
    super.key,
  });

  /// Primary localized screen title.
  final String title;

  /// Optional secondary subtitle displayed directly beneath [title].
  final String? subtitle;

  /// Optional custom leading widget (e.g. back or menu button).
  final Widget? leading;

  /// Optional trailing action widgets.
  final List<Widget>? actions;

  /// Optional bottom preferred-size widget such as [AppTabBar].
  final PreferredSizeWidget? bottom;

  /// Centers the title block when true (defaults to false).
  final bool centerTitle;

  /// Automatically shows a back/drawer button when appropriate.
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => Size.fromHeight(
    AppSpacing.appBarHeight + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: colors.surface.withValues(alpha: 0.0),
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: AppSpacing.appBarHeight,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      systemOverlayStyle: AppSystemUi.overlayStyle,
      leading: leading,
      actions: actions,
      bottom: bottom,
      shape: Border(bottom: BorderSide(color: colors.border)),
      title: subtitle != null && subtitle!.isNotEmpty
          ? Column(
              crossAxisAlignment: centerTitle
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.headlineSmall ?? const TextStyle())
                      .copyWith(color: colors.textPrimary),
                ),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            )
          : Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
              ),
            ),
    );
  }
}
