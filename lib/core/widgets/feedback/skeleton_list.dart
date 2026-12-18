import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../display/app_card.dart';
import 'skeleton_box.dart';
import 'skeleton_line.dart';

/// Vertical skeleton placeholder list resembling clinical patient/appointment
/// cards.
class SkeletonList extends StatelessWidget {
  /// Creates a [SkeletonList].
  const SkeletonList({
    this.itemCount = 5,
    this.showAvatar = true,
    this.spacing = AppSpacing.s12,
    this.shrinkWrap = false,
    this.physics,
    super.key,
  });

  /// Number of placeholder card rows to render.
  final int itemCount;

  /// Shows a circular leading avatar skeleton on each row when true.
  final bool showAvatar;

  /// Vertical gap between skeleton cards.
  final double spacing;

  /// Set true when embedding inside another scrollable widget.
  final bool shrinkWrap;

  /// Optional scroll physics override.
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: EdgeInsets.zero,
      itemCount: itemCount,
      separatorBuilder: (_, _) => SizedBox(height: spacing),
      itemBuilder: (_, _) => AppCard(
        dense: true,
        child: Row(
          children: <Widget>[
            if (showAvatar) ...<Widget>[
              const SkeletonBox(height: 40, isCircle: true),
              const SizedBox(width: AppSpacing.s12),
            ],
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SkeletonLine(widthFactor: 0.65, height: 15),
                  SizedBox(height: AppSpacing.s8),
                  SkeletonLine(widthFactor: 0.42, height: 12),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            const SkeletonBox(width: 56, height: 22),
          ],
        ),
      ),
    );
  }
}
