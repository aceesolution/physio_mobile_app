import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

/// Shimmer loading skeleton matching the Appointments list card layout.
class AppointmentsLoadingSkeleton extends StatelessWidget {
  /// Creates an [AppointmentsLoadingSkeleton].
  const AppointmentsLoadingSkeleton({this.itemCount = 3, super.key});

  /// Number of placeholder appointment cards to render.
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s8,
        AppSpacing.pageMargin,
        AppSpacing.s24,
      ),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s12),
      itemBuilder: (_, _) => const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: SkeletonLine(widthFactor: 0.50, height: 12)),
                SizedBox(width: AppSpacing.s8),
                SkeletonBox(width: 82, height: 22),
              ],
            ),
            SizedBox(height: AppSpacing.s12),
            SkeletonLine(widthFactor: 0.62, height: 16),
            SizedBox(height: AppSpacing.s8),
            SkeletonLine(widthFactor: 0.80, height: 13),
            SizedBox(height: AppSpacing.s12),
            AppDivider(),
            SizedBox(height: AppSpacing.s12),
            Row(
              children: <Widget>[
                Expanded(child: SkeletonBox(height: 44)),
                SizedBox(width: AppSpacing.s8),
                Expanded(child: SkeletonBox(height: 44)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
