import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class DashboardLoadingSkeleton extends StatelessWidget {
  const DashboardLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SkeletonLine(widthFactor: 0.35, height: 14),
        SizedBox(height: AppSpacing.s8),
        SkeletonLine(widthFactor: 0.60, height: 24),
        SizedBox(height: AppSpacing.s8),
        SkeletonLine(widthFactor: 0.42, height: 14),
        SizedBox(height: AppSpacing.s16),
        Row(
          children: <Widget>[
            Expanded(child: _KpiSkeleton()),
            SizedBox(width: AppSpacing.s12),
            Expanded(child: _KpiSkeleton()),
          ],
        ),
        SizedBox(height: AppSpacing.s12),
        Row(
          children: <Widget>[
            Expanded(child: _KpiSkeleton()),
            SizedBox(width: AppSpacing.s12),
            Expanded(child: _KpiSkeleton()),
          ],
        ),
        SizedBox(height: AppSpacing.s16),
        SkeletonBox(height: 160),
        SizedBox(height: AppSpacing.s16),
        SkeletonBox(height: 180),
        SizedBox(height: AppSpacing.s16),
        SkeletonBox(height: 140),
      ],
    );
  }
}

class _KpiSkeleton extends StatelessWidget {
  const _KpiSkeleton();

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
          SkeletonLine(widthFactor: 0.50, height: 22),
          SizedBox(height: AppSpacing.s8),
          SkeletonLine(widthFactor: 0.55, height: 12),
        ],
      ),
    );
  }
}
