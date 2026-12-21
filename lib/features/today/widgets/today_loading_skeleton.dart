import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

/// Shimmer loading skeleton matching the Today KPI grid and queue cards.
class TodayLoadingSkeleton extends StatelessWidget {
  /// Creates a [TodayLoadingSkeleton].
  const TodayLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: _KpiSkeletonCard()),
            SizedBox(width: AppSpacing.s12),
            Expanded(child: _KpiSkeletonCard()),
          ],
        ),
        SizedBox(height: AppSpacing.s12),
        Row(
          children: <Widget>[
            Expanded(child: _KpiSkeletonCard()),
            SizedBox(width: AppSpacing.s12),
            Expanded(child: _KpiSkeletonCard()),
          ],
        ),
        SizedBox(height: AppSpacing.s24),
        SkeletonLine(widthFactor: 0.50, height: 18),
        SizedBox(height: AppSpacing.s12),
        SkeletonBox(height: AppSpacing.inputHeight),
        SizedBox(height: AppSpacing.s12),
        SkeletonList(
          itemCount: 3,
          showAvatar: false,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
        ),
      ],
    );
  }
}

class _KpiSkeletonCard extends StatelessWidget {
  const _KpiSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      dense: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SkeletonLine(widthFactor: 0.72, height: 12),
          SizedBox(height: AppSpacing.s12),
          SkeletonLine(widthFactor: 0.48, height: 22),
          SizedBox(height: AppSpacing.s8),
          SkeletonLine(widthFactor: 0.60, height: 12),
        ],
      ),
    );
  }
}
