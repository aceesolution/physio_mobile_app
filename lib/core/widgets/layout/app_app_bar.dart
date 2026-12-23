import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../config/app_system_ui.dart';

class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.onTitleTap,
    this.leading,
    this.leadingWidth,
    this.actions,
    this.bottom,
    this.centerTitle = false,
    this.automaticallyImplyLeading = true,
    this.toolbarHeight = AppSpacing.appBarHeight,
    this.titleSpacing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final VoidCallback? onTitleTap;
  final Widget? leading;
  final double? leadingWidth;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final double toolbarHeight;
  final double? titleSpacing;

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final Widget? effectiveLeading =
        leading ??
        (automaticallyImplyLeading && canPop
            ? Padding(
                padding: const EdgeInsets.only(left: AppSpacing.s8),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTouchTarget,
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: colors.textPrimary,
                  ),
                ),
              )
            : null);

    final double effectiveTitleSpacing =
        titleSpacing ??
        (effectiveLeading != null ? AppSpacing.s4 : AppSpacing.pageMargin);

    final Widget? effectiveSubtitle =
        subtitleWidget ??
        (subtitle != null && subtitle!.isNotEmpty
            ? Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.2,
                ),
              )
            : null);

    Widget titleBlock = effectiveSubtitle != null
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
                style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
                  fontSize: 17,
                  color: colors.textPrimary,
                  letterSpacing: -0.3,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 3),
              effectiveSubtitle,
            ],
          )
        : Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
              fontSize: 17,
              color: colors.textPrimary,
              letterSpacing: -0.3,
              height: 1.15,
            ),
          );

    if (onTitleTap != null) {
      titleBlock = InkWell(
        onTap: onTitleTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Align(
            alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
            widthFactor: 1.0,
            child: titleBlock,
          ),
        ),
      );
    }

    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: colors.surface.withValues(alpha: 0.0),
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: toolbarHeight,
      titleSpacing: effectiveTitleSpacing,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      systemOverlayStyle: AppSystemUi.overlayStyle,
      leading: effectiveLeading,
      leadingWidth:
          leadingWidth ??
          (effectiveLeading != null
              ? AppSpacing.minTouchTarget + AppSpacing.s8
              : null),
      actions: actions,
      actionsPadding: actions != null && actions!.isNotEmpty
          ? const EdgeInsets.only(right: AppSpacing.s8)
          : null,
      bottom: bottom,
      shape: Border(
        bottom: BorderSide(color: colors.border.withValues(alpha: 0.7)),
      ),
      title: titleBlock,
    );
  }
}
