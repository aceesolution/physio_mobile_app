/// Nepali currency formatting and parsing utilities using integer paisa math.
abstract final class Money {
  static final RegExp _parseCleanupRegex = RegExp(r'[^0-9.\-]');

  /// Formats [amount] with a currency [symbol] and Nepali/Indian digit grouping
  /// (e.g., `42500` -> `Rs. 42,500.00`, `1234567` -> `Rs. 12,34,567.00`).
  static String format(
    num amount, {
    String symbol = 'Rs.',
    bool showDecimals = true,
  }) {
    final paisa = toPaisa(amount);
    return formatPaisa(paisa, symbol: symbol, showDecimals: showDecimals);
  }

  /// Formats [amount] without a currency symbol (e.g., `42,500.00`).
  static String formatPlain(num amount, {bool showDecimals = true}) {
    return formatPaisa(toPaisa(amount), showDecimals: showDecimals);
  }

  /// Formats an integer [paisa] value (`100` paisa = `1` rupee) safely without
  /// floating-point rounding drift.
  static String formatPaisa(
    int paisa, {
    String? symbol,
    bool showDecimals = true,
  }) {
    final isNegative = paisa < 0;
    final absPaisa = paisa.abs();
    final whole = absPaisa ~/ 100;
    final cents = absPaisa % 100;

    final groupedWhole = _groupNepali(whole.toString());
    final numberPart = showDecimals
        ? '$groupedWhole.${cents.toString().padLeft(2, '0')}'
        : groupedWhole;

    final prefix = symbol != null && symbol.isNotEmpty ? '$symbol ' : '';
    return isNegative ? '-$prefix$numberPart' : '$prefix$numberPart';
  }

  /// Converts a rupee [amount] to integer paisa (`amount * 100` rounded).
  static int toPaisa(num amount) {
    if (!amount.isFinite) return 0;
    return (amount * 100).round();
  }

  /// Parses formatted currency text (e.g. `"Rs. 12,34,567.50"`) into rupees.
  ///
  /// Returns `null` when [input] cannot be parsed as a finite number.
  static double? parse(String input) {
    final paisa = parsePaisa(input);
    if (paisa == null) return null;
    return paisa / 100.0;
  }

  /// Parses formatted currency text into integer paisa to prevent precision loss.
  static int? parsePaisa(String input) {
    final cleaned = input.trim().replaceAll(_parseCleanupRegex, '');
    if (cleaned.isEmpty || cleaned == '-' || cleaned == '.') {
      return null;
    }

    final isNegative = cleaned.startsWith('-');
    final unsigned = isNegative ? cleaned.substring(1) : cleaned;
    if (unsigned.contains('-')) return null;

    final parts = unsigned.split('.');
    if (parts.length > 2) return null;

    final wholeStr = parts[0].isEmpty ? '0' : parts[0];
    final whole = int.tryParse(wholeStr);
    if (whole == null) return null;

    var cents = 0;
    if (parts.length == 2 && parts[1].isNotEmpty) {
      final frac = parts[1];
      if (frac.length == 1) {
        final digit = int.tryParse(frac);
        if (digit == null) return null;
        cents = digit * 10;
      } else {
        final firstTwo = int.tryParse(frac.substring(0, 2));
        if (firstTwo == null) return null;
        cents = firstTwo;
        if (frac.length > 2) {
          final third = int.tryParse(frac[2]);
          if (third == null) return null;
          if (third >= 5) cents += 1;
        }
      }
    }

    final total = whole * 100 + cents;
    return isNegative ? -total : total;
  }

  static String _groupNepali(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];

    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.insert(0, remaining);
    }
    return '${groups.join(',')},$lastThree';
  }
}
