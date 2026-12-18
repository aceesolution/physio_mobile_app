import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// 1 px clinical hairline divider (`#E5E7EB`) with optional vertical spacing.
class AppDivider extends StatelessWidget {
  /// Creates a horizontal [AppDivider].
  const AppDivider({
    this.height = 1,
    this.indent = 0,
    this.endIndent = 0,
    super.key,
  }) : _isVertical = false,
       width = 1;

  /// Creates a vertical [AppDivider].
  const AppDivider.vertical({
    this.width = 1,
    this.indent = 0,
    this.endIndent = 0,
    super.key,
  }) : _isVertical = true,
       height = 1;

  /// Vertical space occupied by a horizontal divider.
  final double height;

  /// Horizontal space occupied by a vertical divider.
  final double width;

  /// Leading inset.
  final double indent;

  /// Trailing inset.
  final double endIndent;

  final bool _isVertical;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.border;
    if (_isVertical) {
      return VerticalDivider(
        width: width,
        thickness: 1,
        indent: indent,
        endIndent: endIndent,
        color: color,
      );
    }
    return Divider(
      height: height,
      thickness: 1,
      indent: indent,
      endIndent: endIndent,
      color: color,
    );
  }
}
