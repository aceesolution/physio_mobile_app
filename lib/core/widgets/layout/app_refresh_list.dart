import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../feedback/app_loader.dart';
import '../feedback/skeleton_list.dart';

/// Pull-to-refresh scrollable list with built-in loading, empty, error, and
/// infinite-scroll footer slots plus safe bottom padding.
class AppRefreshList extends StatefulWidget {
  /// Creates an [AppRefreshList].
  const AppRefreshList({
    required this.itemCount,
    required this.itemBuilder,
    required this.onRefresh,
    this.separatorBuilder,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.loadMoreThreshold = 200,
    this.loadingWidget,
    this.emptyWidget,
    this.errorWidget,
    this.padding,
    this.bottomPadding = AppSpacing.s24,
    this.itemSpacing = AppSpacing.s12,
    this.controller,
    super.key,
  });

  /// Number of domain items to render.
  final int itemCount;

  /// Builder for each item at `index`.
  final IndexedWidgetBuilder itemBuilder;

  /// Pull-to-refresh async handler.
  final RefreshCallback onRefresh;

  /// Optional separator builder; defaults to an [itemSpacing] vertical gap.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Shows [loadingWidget] (or [SkeletonList]) when true and [itemCount] is 0.
  final bool isLoading;

  /// Shows a loading footer spinner at the end of the list when true.
  final bool isLoadingMore;

  /// Called when the user scrolls within [loadMoreThreshold] dp of the end.
  final VoidCallback? onLoadMore;

  /// Distance in dp from the bottom edge that triggers [onLoadMore].
  final double loadMoreThreshold;

  /// Custom initial loading view; defaults to [SkeletonList].
  final Widget? loadingWidget;

  /// Displayed when not loading/errored and [itemCount] is `0`.
  final Widget? emptyWidget;

  /// Displayed instead of the list when provided.
  final Widget? errorWidget;

  /// Outer list padding; safe-area bottom inset is added automatically.
  final EdgeInsetsGeometry? padding;

  /// Extra bottom scroll clearance above gesture bar / FAB.
  final double bottomPadding;

  /// Default gap between items when [separatorBuilder] is omitted.
  final double itemSpacing;

  /// Optional external scroll controller.
  final ScrollController? controller;

  @override
  State<AppRefreshList> createState() => _AppRefreshListState();
}

class _AppRefreshListState extends State<AppRefreshList> {
  bool _loadMoreDispatched = false;

  @override
  void didUpdateWidget(covariant AppRefreshList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isLoadingMore && oldWidget.isLoadingMore) {
      _loadMoreDispatched = false;
    }
    if (widget.itemCount != oldWidget.itemCount) {
      _loadMoreDispatched = false;
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (widget.onLoadMore == null ||
        widget.isLoading ||
        widget.isLoadingMore ||
        _loadMoreDispatched) {
      return false;
    }
    final metrics = notification.metrics;
    if (metrics.maxScrollExtent > 0 &&
        metrics.pixels >= metrics.maxScrollExtent - widget.loadMoreThreshold) {
      _loadMoreDispatched = true;
      widget.onLoadMore!();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final effectivePadding =
        widget.padding ??
        EdgeInsets.fromLTRB(
          0,
          AppSpacing.s12,
          0,
          widget.bottomPadding + safeBottom,
        );

    Widget wrapPullToRefresh(Widget scrollable) {
      return RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: widget.onRefresh,
        child: scrollable,
      );
    }

    if (widget.isLoading && widget.itemCount == 0) {
      return widget.loadingWidget ??
          Padding(padding: effectivePadding, child: const SkeletonList());
    }

    if (widget.errorWidget != null && widget.itemCount == 0) {
      return wrapPullToRefresh(
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: effectivePadding,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: widget.errorWidget!,
            ),
          ),
        ),
      );
    }

    if (widget.itemCount == 0) {
      return wrapPullToRefresh(
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: effectivePadding,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: widget.emptyWidget ?? const SizedBox.shrink(),
            ),
          ),
        ),
      );
    }

    final totalCount = widget.itemCount + (widget.isLoadingMore ? 1 : 0);

    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: wrapPullToRefresh(
        ListView.separated(
          controller: widget.controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: effectivePadding,
          itemCount: totalCount,
          separatorBuilder: (context, index) {
            if (index >= widget.itemCount - 1) {
              return SizedBox(height: widget.itemSpacing);
            }
            return widget.separatorBuilder?.call(context, index) ??
                SizedBox(height: widget.itemSpacing);
          },
          itemBuilder: (context, index) {
            if (index >= widget.itemCount) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.s12),
                child: AppLoader(size: 22, strokeWidth: 2),
              );
            }
            return widget.itemBuilder(context, index);
          },
        ),
      ),
    );
  }
}
