import 'package:nepali_utils/nepali_utils.dart';

/// Shared Bikram Sambat (BS) <-> Gregorian (AD) conversion and formatting
/// utilities.
///
/// The app displays and picks dates strictly in Nepali BS while keeping
/// backend API query parameters and JSON payloads in AD (`YYYY-MM-DD`).
abstract final class NepaliDateHelper {
  /// Earliest AD date reliably supported by `nepali_utils` BS tables.
  static final DateTime minSupportedAd = DateTime(1944, 1, 1);

  /// Latest AD date reliably supported by `nepali_utils` BS tables.
  static final DateTime maxSupportedAd = DateTime(2043, 12, 31);

  static const List<String> _monthNamesEn = <String>[
    'Baisakh',
    'Jestha',
    'Asar',
    'Shrawan',
    'Bhadra',
    'Aswin',
    'Kartik',
    'Mangsir',
    'Poush',
    'Magh',
    'Falgun',
    'Chaitra',
  ];

  static const List<String> _monthNamesShort = <String>[
    'Bai',
    'Jes',
    'Asa',
    'Shr',
    'Bha',
    'Asw',
    'Kar',
    'Man',
    'Pou',
    'Mag',
    'Fal',
    'Cha',
  ];

  static const List<String> weekdayLabels = <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  /// Converts an AD [DateTime] (using local year/month/day only, ignoring time
  /// and device timezone offsets) to [NepaliDateTime].
  ///
  /// Uses a pure UTC calendar-day offset from `1913-04-13` (BS `1970-01-01`)
  /// and `nepali_utils`'s exact BS month lengths (`totalDays`) to avoid the
  /// Nepal `+05:45` 1986-DST off-by-one bug in `nepali_utils` 3.x.
  static NepaliDateTime toBs(DateTime adDate) {
    final normalized = DateTime(adDate.year, adDate.month, adDate.day);
    final clamped = clampAd(normalized);
    var remaining = DateTime.utc(
      clamped.year,
      clamped.month,
      clamped.day,
    ).difference(DateTime.utc(1913, 4, 13)).inDays;

    var bsYear = 1970;
    var bsMonth = 1;
    var bsDay = 1;

    while (remaining > 0) {
      final daysInMonth = NepaliDateTime(bsYear, bsMonth, 1).totalDays;
      final daysLeftInMonth = daysInMonth - bsDay + 1;
      if (remaining >= daysLeftInMonth) {
        remaining -= daysLeftInMonth;
        bsDay = 1;
        bsMonth += 1;
        if (bsMonth > 12) {
          bsMonth = 1;
          bsYear += 1;
        }
      } else {
        bsDay += remaining;
        remaining = 0;
      }
    }

    return NepaliDateTime(bsYear, bsMonth, bsDay);
  }

  /// Converts a [NepaliDateTime] to a local AD [DateTime] at midnight.
  static DateTime toAd(NepaliDateTime bsDate) {
    final ad = bsDate.toDateTime();
    return DateTime(ad.year, ad.month, ad.day);
  }

  /// Returns today's date in Nepali BS.
  static NepaliDateTime todayBs() => toBs(DateTime.now());

  /// Clamps an AD date within the supported BS conversion range.
  static DateTime clampAd(DateTime adDate) {
    final normalized = DateTime(adDate.year, adDate.month, adDate.day);
    if (normalized.isBefore(minSupportedAd)) return minSupportedAd;
    if (normalized.isAfter(maxSupportedAd)) return maxSupportedAd;
    return normalized;
  }

  /// Parses an ISO date string (`YYYY-MM-DD`, ignoring any trailing time part)
  /// into a local [DateTime].
  static DateTime? parseIsoDate(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final datePart = trimmed.split('T').first;
    final parts = datePart.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    return DateTime(y, m, d);
  }

  /// Parses a BS ISO date string (`YYYY-MM-DD`) into a [NepaliDateTime].
  static NepaliDateTime? parseBsIsoDate(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 32) return null;
    try {
      return NepaliDateTime(y, m, d);
    } catch (_) {
      return null;
    }
  }

  /// Formats an AD [DateTime] as `YYYY-MM-DD` (for backend API calls).
  static String formatAdIso(DateTime adDate) {
    final y = adDate.year.toString().padLeft(4, '0');
    final m = adDate.month.toString().padLeft(2, '0');
    final d = adDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Formats a [NepaliDateTime] as `YYYY-MM-DD` (e.g. `2083-09-16`).
  static String formatBsIso(NepaliDateTime bsDate) {
    final y = bsDate.year.toString().padLeft(4, '0');
    final m = bsDate.month.toString().padLeft(2, '0');
    final d = bsDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Converts an AD [DateTime] directly to BS `YYYY-MM-DD`.
  static String formatAdAsBsIso(DateTime adDate) => formatBsIso(toBs(adDate));

  /// Converts an AD ISO date string (`YYYY-MM-DD`) to BS `YYYY-MM-DD`.
  /// Returns `null` if [adIso] is empty, or the original string if unparseable.
  static String? formatAdStringAsBsIso(String? adIso) {
    if (adIso == null || adIso.trim().isEmpty) return null;
    final parsed = parseIsoDate(adIso);
    if (parsed == null) return adIso.trim();
    return formatAdAsBsIso(parsed);
  }

  /// Converts a BS ISO date string (`YYYY-MM-DD`) to AD `YYYY-MM-DD`.
  static String? formatBsStringAsAdIso(String? bsIso) {
    final parsed = parseBsIsoDate(bsIso);
    if (parsed == null) return null;
    return formatAdIso(toAd(parsed));
  }

  /// Returns the English name of a BS month (`1` = Baisakh .. `12` = Chaitra).
  static String bsMonthName(int month) {
    if (month < 1 || month > 12) return '';
    return _monthNamesEn[month - 1];
  }

  /// Returns the short 3-letter name of a BS month (`1` = Bai .. `12` = Cha).
  static String bsMonthShortName(int month) {
    if (month < 1 || month > 12) return '';
    return _monthNamesShort[month - 1];
  }

  /// Formats a BS date as e.g. `Poush 16, 2083`.
  static String formatBsReadable(NepaliDateTime bsDate) {
    final month = bsMonthName(bsDate.month);
    return '$month ${bsDate.day}, ${bsDate.year}';
  }

  /// Converts an AD [DateTime] to readable BS text (e.g. `Poush 16, 2083`).
  static String formatAdAsBsReadable(DateTime adDate) =>
      formatBsReadable(toBs(adDate));

  /// Returns the number of days in the given BS [year] and [month].
  static int daysInBsMonth(int year, int month) {
    return NepaliDateTime(year, month, 1).totalDays;
  }

  /// Returns 0-based weekday index (`0` = Sun .. `6` = Sat) for the given BS date.
  static int sundayBasedWeekday(NepaliDateTime bsDate) {
    // Dart DateTime.weekday: 1=Mon..7=Sun -> convert to 0=Sun..6=Sat
    final ad = toAd(bsDate);
    return ad.weekday % 7;
  }
}
