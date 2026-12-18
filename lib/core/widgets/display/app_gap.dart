import 'package:flutter/widgets.dart';

import '../../../app/theme/app_spacing.dart';

/// Fixed-dimension spacing widgets aligned to the 4 dp spacing scale.
class AppGap extends StatelessWidget {
  /// Creates a square [AppGap] of [size] along both axes.
  const AppGap(this.size, {super.key});

  /// 4 dp gap.
  const AppGap.s4({super.key}) : size = AppSpacing.s4;

  /// 8 dp gap.
  const AppGap.s8({super.key}) : size = AppSpacing.s8;

  /// 12 dp gap.
  const AppGap.s12({super.key}) : size = AppSpacing.s12;

  /// 16 dp gap.
  const AppGap.s16({super.key}) : size = AppSpacing.s16;

  /// 20 dp gap.
  const AppGap.s20({super.key}) : size = AppSpacing.s20;

  /// 24 dp gap.
  const AppGap.s24({super.key}) : size = AppSpacing.s24;

  /// 32 dp gap.
  const AppGap.s32({super.key}) : size = AppSpacing.s32;

  /// Gap size in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}
