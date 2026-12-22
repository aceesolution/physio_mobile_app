import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../data/appointments_view_models.dart';

/// Horizontally scrollable dual-date (BS primary / AD secondary) day selector.
///
/// The active day uses the design system's 10% brand tint and brand border so
/// brand isolation rules are preserved.
class AppointmentsDayStrip extends StatelessWidget {
  /// Creates an [AppointmentsDayStrip].
  const AppointmentsDayStrip({
    required this.days,
    required this.selectedDayId,
    required this.onDaySelected,
    this.horizontalPadding = AppSpacing.pageMargin,
    super.key,
  });

  /// Ordered day options rendered horizontally.
  final List<AppointmentDayOption> days;

  /// Currently active [AppointmentDayOption.id].
  final String selectedDayId;

  /// Called with the tapped day's id.
  final ValueChanged<String> onDaySelected;

  /// Horizontal inset matching the surrounding page margin.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: List<Widget>.generate(days.length, (index) {
          final day = days[index];
          final isSelected = day.id == selectedDayId;

          final background = isSelected
              ? colors.brandSelectedTint
              : colors.surface;
          final borderColor = isSelected ? colors.brandPrimary : colors.border;
          final primaryFg = isSelected
              ? colors.brandPrimary
              : colors.textPrimary;
          final secondaryFg = isSelected
              ? colors.brandPrimary
              : colors.textSecondaryDate;

          return Padding(
            padding: EdgeInsets.only(
              right: index < days.length - 1 ? AppSpacing.s8 : 0,
            ),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: '${day.weekdayLabel} ${day.bsDayLabel} ${day.adDateLabel}',
              child: Material(
                color: background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                child: InkWell(
                  onTap: () => onDaySelected(day.id),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 58,
                      minHeight: 72,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusControl,
                      ),
                      border: Border.all(
                        color: borderColor,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          day.weekdayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.labelSmall ?? const TextStyle())
                              .copyWith(color: secondaryFg),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.bsDayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabular(
                            (textTheme.titleMedium ?? const TextStyle())
                                .copyWith(
                                  color: primaryFg,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          day.adDateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.tabular(
                            (textTheme.labelSmall ?? const TextStyle())
                                .copyWith(
                                  color: secondaryFg,
                                  fontWeight: FontWeight.w400,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
