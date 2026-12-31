import 'package:flutter/material.dart';
import 'package:nepali_utils/nepali_utils.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../utils/nepali_date_helper.dart';

/// Shows an app-themed Nepali Bikram Sambat (BS) calendar picker dialog and
/// returns the selected date converted to local AD [DateTime] (midnight) so
/// backend API requests remain in `YYYY-MM-DD` AD seamlessly.
Future<DateTime?> showAppBsDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
}) async {
  final pickedBs = await showAppBsNepaliDatePicker(
    context: context,
    initialDate: NepaliDateHelper.toBs(initialDate),
    firstDate: NepaliDateHelper.toBs(firstDate),
    lastDate: NepaliDateHelper.toBs(lastDate),
    helpText: helpText,
  );
  if (pickedBs == null) return null;
  return NepaliDateHelper.toAd(pickedBs);
}

/// Shows an app-themed Nepali Bikram Sambat (BS) calendar picker dialog and
/// returns the selected [NepaliDateTime].
Future<NepaliDateTime?> showAppBsNepaliDatePicker({
  required BuildContext context,
  required NepaliDateTime initialDate,
  required NepaliDateTime firstDate,
  required NepaliDateTime lastDate,
  String? helpText,
}) {
  return showDialog<NepaliDateTime>(
    context: context,
    builder: (dialogContext) => AppBsDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
    ),
  );
}

/// Responsive, app-themed Nepali BS calendar dialog.
class AppBsDatePickerDialog extends StatefulWidget {
  const AppBsDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.helpText,
    super.key,
  });

  final NepaliDateTime initialDate;
  final NepaliDateTime firstDate;
  final NepaliDateTime lastDate;
  final String? helpText;

  @override
  State<AppBsDatePickerDialog> createState() => _AppBsDatePickerDialogState();
}

class _AppBsDatePickerDialogState extends State<AppBsDatePickerDialog> {
  late final NepaliDateTime _first;
  late final NepaliDateTime _last;
  late final NepaliDateTime _today;
  late NepaliDateTime _selected;
  late int _displayYear;
  late int _displayMonth;

  @override
  void initState() {
    super.initState();
    _first = _dateOnly(widget.firstDate);
    _last = _dateOnly(widget.lastDate);
    _today = _dateOnly(NepaliDateHelper.todayBs());
    _selected = _clamp(_dateOnly(widget.initialDate));
    _displayYear = _selected.year;
    _displayMonth = _selected.month;
  }

  NepaliDateTime _dateOnly(NepaliDateTime d) =>
      NepaliDateTime(d.year, d.month, d.day);

  int _key(NepaliDateTime d) => d.year * 10000 + d.month * 100 + d.day;

  NepaliDateTime _clamp(NepaliDateTime d) {
    final k = _key(d);
    if (k < _key(_first)) return _first;
    if (k > _key(_last)) return _last;
    return d;
  }

  bool _isInRange(NepaliDateTime d) {
    final k = _key(d);
    return k >= _key(_first) && k <= _key(_last);
  }

  bool _isSameDay(NepaliDateTime a, NepaliDateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _canGoPrevMonth {
    final prevYear = _displayMonth == 1 ? _displayYear - 1 : _displayYear;
    final prevMonth = _displayMonth == 1 ? 12 : _displayMonth - 1;
    final firstKey = _first.year * 100 + _first.month;
    return (prevYear * 100 + prevMonth) >= firstKey;
  }

  bool get _canGoNextMonth {
    final nextYear = _displayMonth == 12 ? _displayYear + 1 : _displayYear;
    final nextMonth = _displayMonth == 12 ? 1 : _displayMonth + 1;
    final lastKey = _last.year * 100 + _last.month;
    return (nextYear * 100 + nextMonth) <= lastKey;
  }

  void _stepMonth(int delta) {
    var year = _displayYear;
    var month = _displayMonth + delta;
    if (month < 1) {
      month = 12;
      year -= 1;
    } else if (month > 12) {
      month = 1;
      year += 1;
    }
    if (year < _first.year || year > _last.year) return;
    setState(() {
      _displayYear = year;
      _displayMonth = month;
    });
  }

  void _selectMonth(int? month) {
    if (month == null) return;
    final clamped = _clamp(NepaliDateTime(_displayYear, month, 1));
    setState(() {
      _displayYear = clamped.year;
      _displayMonth = clamped.month;
    });
  }

  void _selectYear(int? year) {
    if (year == null) return;
    final clamped = _clamp(NepaliDateTime(year, _displayMonth, 1));
    setState(() {
      _displayYear = clamped.year;
      _displayMonth = clamped.month;
    });
  }

  void _jumpToToday() {
    if (!_isInRange(_today)) return;
    setState(() {
      _selected = _today;
      _displayYear = _today.year;
      _displayMonth = _today.month;
    });
  }

  List<int> _availableMonthsForYear(int year) {
    final start = year == _first.year ? _first.month : 1;
    final end = year == _last.year ? _last.month : 12;
    return <int>[for (var m = start; m <= end; m++) m];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final months = _availableMonthsForYear(_displayYear);
    final safeMonth = months.contains(_displayMonth)
        ? _displayMonth
        : months.first;
    final daysInMonth = NepaliDateHelper.daysInBsMonth(_displayYear, safeMonth);
    final startWeekday = NepaliDateHelper.sundayBasedWeekday(
      NepaliDateTime(_displayYear, safeMonth, 1),
    );
    final totalCells = startWeekday + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final todaySelectable = _isInRange(_today);

    final years = <int>[
      for (var y = _first.year; y <= _last.year; y++) y,
    ];

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSheet),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s16,
                  AppSpacing.s12,
                ),
                decoration: BoxDecoration(
                  color: colors.brandPrimary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusSheet),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            widget.helpText ?? 'Select date',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusBadge,
                            ),
                          ),
                          child: Text(
                            'BS',
                            style: (textTheme.labelSmall ?? const TextStyle())
                                .copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      NepaliDateHelper.formatBsReadable(_selected),
                      style: AppTextStyles.tabular(
                        (textTheme.titleLarge ?? const TextStyle()).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      NepaliDateHelper.formatBsIso(_selected),
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s12,
                  AppSpacing.s12,
                  AppSpacing.s12,
                  AppSpacing.s8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Month / Year bar
                    Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Previous month',
                          visualDensity: VisualDensity.compact,
                          onPressed: _canGoPrevMonth
                              ? () => _stepMonth(-1)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Flexible(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: safeMonth,
                                    isDense: true,
                                    isExpanded: true,
                                    dropdownColor: colors.surface,
                                    style:
                                        (textTheme.labelLarge ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                    items: months
                                        .map(
                                          (m) => DropdownMenuItem<int>(
                                            value: m,
                                            child: Text(
                                              NepaliDateHelper.bsMonthName(m),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(growable: false),
                                    onChanged: _selectMonth,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _displayYear,
                                  isDense: true,
                                  dropdownColor: colors.surface,
                                  style: AppTextStyles.tabular(
                                    (textTheme.labelLarge ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  items: years
                                      .map(
                                        (y) => DropdownMenuItem<int>(
                                          value: y,
                                          child: Text('$y'),
                                        ),
                                      )
                                      .toList(growable: false),
                                  onChanged: _selectYear,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next month',
                          visualDensity: VisualDensity.compact,
                          onPressed: _canGoNextMonth
                              ? () => _stepMonth(1)
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    // Weekday headers
                    Row(
                      children: NepaliDateHelper.weekdayLabels
                          .map(
                            (label) => Expanded(
                              child: Center(
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  style:
                                      (textTheme.labelSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: label == 'Sat'
                                                ? colors.danger.text
                                                : colors.textSubtle,
                                            fontWeight: FontWeight.w600,
                                          ),
                                ),
                              ),
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: 6),
                    // Calendar grid
                    for (var row = 0; row < rowCount; row++)
                      Row(
                        children: List<Widget>.generate(7, (col) {
                          final cellIndex = row * 7 + col;
                          final day = cellIndex - startWeekday + 1;
                          if (day < 1 || day > daysInMonth) {
                            return const Expanded(child: SizedBox(height: 36));
                          }
                          final cellDate = NepaliDateTime(
                            _displayYear,
                            safeMonth,
                            day,
                          );
                          final enabled = _isInRange(cellDate);
                          final isSelected = _isSameDay(cellDate, _selected);
                          final isToday = _isSameDay(cellDate, _today);
                          final isSaturday = col == 6;

                          Color textColor;
                          if (isSelected) {
                            textColor = Colors.white;
                          } else if (!enabled) {
                            textColor = colors.textSubtle.withValues(
                              alpha: 0.45,
                            );
                          } else if (isSaturday) {
                            textColor = colors.danger.text;
                          } else {
                            textColor = colors.textPrimary;
                          }

                          return Expanded(
                            child: SizedBox(
                              height: 36,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: enabled
                                    ? () => setState(() => _selected = cellDate)
                                    : null,
                                child: Center(
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? colors.brandPrimary
                                          : null,
                                      shape: BoxShape.circle,
                                      border: !isSelected && isToday
                                          ? Border.all(
                                              color: colors.brandPrimary,
                                              width: 1.5,
                                            )
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$day',
                                      style: AppTextStyles.tabular(
                                        (textTheme.bodySmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: textColor,
                                              fontWeight: isSelected || isToday
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    const SizedBox(height: AppSpacing.s8),
                    Divider(height: 1, color: colors.border),
                    const SizedBox(height: AppSpacing.s4),
                    // Actions
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s4,
                      runSpacing: AppSpacing.s4,
                      children: <Widget>[
                        TextButton(
                          onPressed: todaySelectable ? _jumpToToday : null,
                          child: const Text('Today'),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(context).pop(_selected),
                              child: Text(
                                'OK',
                                style: TextStyle(
                                  color: colors.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
