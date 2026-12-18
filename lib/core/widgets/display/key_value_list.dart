import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import 'info_row.dart';

/// Item model rendered inside a [KeyValueList].
@immutable
class KeyValueItem {
  /// Creates a [KeyValueItem].
  const KeyValueItem({
    required this.label,
    this.value,
    this.valueWidget,
    this.copyValue,
    this.copiedMessage,
    this.enableCopy = false,
  });

  /// Row label.
  final String label;

  /// String value displayed when [valueWidget] is null.
  final String? value;

  /// Custom value widget.
  final Widget? valueWidget;

  /// Text copied on long press; defaults to [value].
  final String? copyValue;

  /// Localized snackbar message shown after copy.
  final String? copiedMessage;

  /// Enables long-press clipboard copy for this row.
  final bool enableCopy;
}

/// Vertical list of [InfoRow] entries with optional hairline dividers.
class KeyValueList extends StatelessWidget {
  /// Creates a [KeyValueList].
  const KeyValueList({
    required this.items,
    this.showDividers = true,
    this.spacing = AppSpacing.s4,
    super.key,
  });

  /// Ordered key-value rows to display.
  final List<KeyValueItem> items;

  /// Renders a 1 px `#E5E7EB` divider between rows when true.
  final bool showDividers;

  /// Vertical gap between items when [showDividers] is false.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(items.length, (index) {
        final item = items[index];
        final isLast = index == items.length - 1;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            InfoRow(
              label: item.label,
              value: item.value,
              valueWidget: item.valueWidget,
              copyValue: item.copyValue,
              copiedMessage: item.copiedMessage,
              enableCopy: item.enableCopy,
            ),
            if (!isLast)
              showDividers
                  ? Divider(height: 1, thickness: 1, color: colors.border)
                  : SizedBox(height: spacing),
          ],
        );
      }),
    );
  }
}
