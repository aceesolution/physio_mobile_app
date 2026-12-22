import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

/// Shimmer loading skeleton matching the Patients directory card layout.
class PatientsLoadingSkeleton extends StatelessWidget {
  /// Creates a [PatientsLoadingSkeleton].
  const PatientsLoadingSkeleton({this.itemCount = 4, super.key});

  /// Number of placeholder patient cards to render.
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
                SkeletonBox(height: 40, isCircle: true),
                SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SkeletonLine(widthFactor: 0.62, height: 15),
                      SizedBox(height: AppSpacing.s8),
                      SkeletonLine(widthFactor: 0.38, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.s8),
                SkeletonBox(width: 64, height: 22),
              ],
            ),
            SizedBox(height: AppSpacing.s12),
            Row(
              children: <Widget>[
                Expanded(child: SkeletonLine(widthFactor: 0.70, height: 13)),
                SizedBox(width: AppSpacing.s12),
                SkeletonBox(width: 72, height: 13),
              ],
            ),
            SizedBox(height: AppSpacing.s8),
            SkeletonBox(height: 6, borderRadius: AppSpacing.radiusPill),
          ],
        ),
      ),
    );
  }
}
