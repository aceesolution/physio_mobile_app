import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../feedback/app_snackbar.dart';

/// Label/value row that wraps gracefully on narrow screens (320 dp+) and
/// supports optional long-press to copy.
class InfoRow extends StatelessWidget {
  /// Creates an [InfoRow].
  const InfoRow({
    required this.label,
    this.value,
    this.valueWidget,
    this.copyValue,
    this.copiedMessage,
    this.enableCopy = false,
    super.key,
  }) : assert(
         value != null || valueWidget != null,
         'Either value or valueWidget must be provided',
       );

  /// Descriptor label shown on the left (or above when stacked).
  final String label;

  /// String value shown on the right (or below when stacked).
  final String? value;

  /// Custom widget replacing [value] when rich formatting is needed.
  final Widget? valueWidget;

  /// Explicit text copied on long press; defaults to [value].
  final String? copyValue;

  /// Localized snackbar confirmation shown after copying; omit to skip banner.
  final String? copiedMessage;

  /// Enables long-press-to-copy onto the system clipboard.
  final bool enableCopy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final textToCopy = copyValue ?? value;
    final canCopy = enableCopy && textToCopy != null && textToCopy.isNotEmpty;

    final labelWidget = Text(
      label,
      style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
        color: colors.textSecondary,
      ),
    );

    final resolvedValueWidget =
        valueWidget ??
        Text(
          value!,
          style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        );

    final rowContent = LayoutBuilder(
      builder: (context, constraints) {
        final shouldStack =
            constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(14) > 17;

        if (shouldStack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              labelWidget,
              const SizedBox(height: 2),
              resolvedValueWidget,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(flex: 2, child: labelWidget),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.end,
                  child: resolvedValueWidget,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!canCopy) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
        child: rowContent,
      );
    }

    return InkWell(
      onLongPress: () => _copyToClipboard(context, textToCopy),
      borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s8,
          ),
          child: Align(alignment: Alignment.centerLeft, child: rowContent),
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted && copiedMessage != null && copiedMessage!.isNotEmpty) {
      AppSnackbar.info(context, message: copiedMessage!);
    }
  }
}
