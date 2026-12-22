import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

/// Shimmer loading skeleton matching the grouped More navigation menu.
class MoreLoadingSkeleton extends StatelessWidget {
  /// Creates a [MoreLoadingSkeleton].
  const MoreLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SkeletonLine(widthFactor: 0.24, height: 12),
        SizedBox(height: AppSpacing.s8),
        _GroupSkeleton(rowCount: 1),
        SizedBox(height: AppSpacing.s20),
        SkeletonLine(widthFactor: 0.28, height: 12),
        SizedBox(height: AppSpacing.s8),
        _GroupSkeleton(rowCount: 3),
        SizedBox(height: AppSpacing.s20),
        SkeletonLine(widthFactor: 0.30, height: 12),
        SizedBox(height: AppSpacing.s8),
        _GroupSkeleton(rowCount: 2),
      ],
    );
  }
}

class _GroupSkeleton extends StatelessWidget {
  const _GroupSkeleton({required this.rowCount});

  final int rowCount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(rowCount, (index) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s12,
                ),
                child: Row(
                  children: <Widget>[
                    SkeletonBox(
                      width: 36,
                      height: 36,
                      borderRadius: AppSpacing.radiusControl,
                    ),
                    SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: SkeletonLine(widthFactor: 0.55, height: 15),
                    ),
                    SizedBox(width: AppSpacing.s12),
                    SkeletonBox(width: 14, height: 14),
                  ],
                ),
              ),
              if (index < rowCount - 1) const AppDivider(),
            ],
          );
        }),
      ),
    );
  }
}
