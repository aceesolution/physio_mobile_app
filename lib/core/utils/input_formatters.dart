import 'package:flutter/services.dart';

/// Reusable [TextInputFormatter] factories for clinical and billing inputs.
abstract final class AppInputFormatters {
  /// Allows ASCII digits only, optionally capped at [maxLength].
  static List<TextInputFormatter> digitsOnly({int? maxLength}) {
    return <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
    ];
  }

  /// Allows up to 10 ASCII digits for Nepali mobile numbers.
  static List<TextInputFormatter> phone() => digitsOnly(maxLength: 10);

  /// Allows digits with at most one decimal point and [maxDecimals] places.
  static TextInputFormatter decimalAmount({int maxDecimals = 2}) {
    return _DecimalAmountInputFormatter(maxDecimals: maxDecimals);
  }

  /// Converts all typed or pasted characters to uppercase.
  static TextInputFormatter uppercase() => const _UppercaseInputFormatter();

  /// Strips leading whitespace from the beginning of the field.
  static TextInputFormatter noLeadingSpace() =>
      const _NoLeadingSpaceInputFormatter();
}

class _DecimalAmountInputFormatter extends TextInputFormatter {
  const _DecimalAmountInputFormatter({required this.maxDecimals});

  final int maxDecimals;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    final pattern = maxDecimals > 0
        ? RegExp('^\\d*\\.?\\d{0,$maxDecimals}\$')
        : RegExp(r'^\d*$');

    if (pattern.hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  }
}

class _UppercaseInputFormatter extends TextInputFormatter {
  const _UppercaseInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    if (upper == newValue.text) return newValue;
    return newValue.copyWith(text: upper);
  }
}

class _NoLeadingSpaceInputFormatter extends TextInputFormatter {
  const _NoLeadingSpaceInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final trimmed = newValue.text.replaceFirst(RegExp(r'^\s+'), '');
    if (trimmed == newValue.text) return newValue;

    final removed = newValue.text.length - trimmed.length;
    final baseOffset = (newValue.selection.baseOffset - removed).clamp(
      0,
      trimmed.length,
    );
    final extentOffset = (newValue.selection.extentOffset - removed).clamp(
      0,
      trimmed.length,
    );
    return TextEditingValue(
      text: trimmed,
      selection: TextSelection(
        baseOffset: baseOffset,
        extentOffset: extentOffset,
      ),
    );
  }
}
