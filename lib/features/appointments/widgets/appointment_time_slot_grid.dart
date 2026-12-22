import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../data/book_slot_models.dart';

/// Responsive time-slot selector grid (`3` columns on standard phones, `2`
/// columns on very narrow widths or large text scales) with 48 dp hit targets.
class AppointmentTimeSlotGrid extends StatelessWidget {
  /// Creates an [AppointmentTimeSlotGrid].
  const AppointmentTimeSlotGrid({
    required this.slots,
    required this.selectedSlotId,
    required this.onSlotSelected,
    this.enabled = true,
    super.key,
  });

  /// Ordered time slots to display.
  final List<BookSlotTimeOption> slots;

  /// Currently selected [BookSlotTimeOption.id], or `null` if none chosen.
  final String? selectedSlotId;

  /// Called when an available slot is tapped.
  final ValueChanged<String> onSlotSelected;

  /// Disables all slots when false.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final columns = (constraints.maxWidth < 280 || textScale > 1.25)
            ? 2
            : 3;

        final rows = <Widget>[];
        for (var i = 0; i < slots.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var col = 0; col < columns; col++) {
            final index = i + col;
            if (col > 0) {
              rowChildren.add(const SizedBox(width: AppSpacing.s8));
            }
            if (index < slots.length) {
              final slot = slots[index];
              rowChildren.add(
                Expanded(
                  child: _TimeSlotButton(
                    slot: slot,
                    selected: slot.id == selectedSlotId,
                    enabled: enabled && slot.isAvailable,
                    onTap: () => onSlotSelected(slot.id),
                  ),
                ),
              );
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(Row(children: rowChildren));
          if (i + columns < slots.length) {
            rows.add(const SizedBox(height: AppSpacing.s8));
          }
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _TimeSlotButton extends StatelessWidget {
  const _TimeSlotButton({
    required this.slot,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final BookSlotTimeOption slot;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final Color bg;
    final Color borderColor;
    final Color fg;

    if (!enabled) {
      bg = colors.hoverGhost;
      borderColor = colors.border;
      fg = colors.textSubtle;
    } else if (selected) {
      bg = colors.brandSelectedTint;
      borderColor = colors.brandPrimary;
      fg = colors.brandPrimary;
    } else {
      bg = colors.surface;
      borderColor = colors.inputBorder;
      fg = colors.textPrimary;
    }

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: slot.label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(
                color: borderColor,
                width: selected && enabled ? 1.5 : 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              slot.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.tabular(
                (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  color: fg,
                  fontWeight: selected && enabled
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
