import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Standard mobile scaffold with `#F6F8FA` clinical canvas background,
/// SafeArea, optional banner slot under the app bar, sticky bottom action bar,
/// pull-to-refresh support, and 16 dp page padding.
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  const AppScaffold({
    required this.body,
    this.appBar,
    this.banner,
    this.bottomActionBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.usePagePadding = true,
    this.bodyPadding,
    this.onRefresh,
    this.resizeToAvoidBottomInset = true,
    this.backgroundColor,
    super.key,
  });

  /// Primary screen content.
  final Widget body;

  /// Optional top app bar (e.g. [AppAppBar]).
  final PreferredSizeWidget? appBar;

  /// Optional inline banner placed directly beneath [appBar].
  final Widget? banner;

  /// Optional sticky action bar anchored at the bottom of the screen.
  final Widget? bottomActionBar;

  /// Optional bottom navigation bar (e.g. [AppBottomNavBar]).
  final Widget? bottomNavigationBar;

  /// Optional floating quick action button (e.g. [AppQuickActionButton]).
  final Widget? floatingActionButton;

  /// Applies 16 dp horizontal page margin around [body] when true.
  final bool usePagePadding;

  /// Custom body padding overriding [usePagePadding].
  final EdgeInsetsGeometry? bodyPadding;

  /// Optional pull-to-refresh callback; requires [body] to be scrollable.
  final RefreshCallback? onRefresh;

  /// Resizes body above the soft keyboard when true.
  final bool resizeToAvoidBottomInset;

  /// Optional canvas background override; defaults to `colors.canvas`.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final effectivePadding =
        bodyPadding ??
        (usePagePadding
            ? const EdgeInsets.symmetric(horizontal: AppSpacing.pageMargin)
            : EdgeInsets.zero);

    Widget content = Padding(padding: effectivePadding, child: body);

    if (onRefresh != null) {
      content = RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: onRefresh!,
        child: content,
      );
    }

    Widget? combinedBottom;
    if (bottomActionBar != null && bottomNavigationBar != null) {
      combinedBottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[bottomActionBar!, bottomNavigationBar!],
      );
    } else {
      combinedBottom = bottomActionBar ?? bottomNavigationBar;
    }

    return Scaffold(
      backgroundColor: backgroundColor ?? colors.canvas,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: combinedBottom,
      body: SafeArea(
        top: appBar == null,
        bottom: combinedBottom == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ?banner,
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}
