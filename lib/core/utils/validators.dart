/// Pure form-field validation helpers returning localized [String?] errors.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _nepaliMobileRegex = RegExp(r'^9[0-9]{9}$');
  static final RegExp _panRegex = RegExp(r'^[0-9]{9}$');
  static final RegExp _otp6Regex = RegExp(r'^[0-9]{6}$');

  /// Fails if [value] is null or contains only whitespace.
  static String? required(String? value, {required String message}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Fails if trimmed [value] has fewer than [min] characters.
  ///
  /// Empty strings pass when [allowEmpty] is true so optional fields work
  /// cleanly alongside [required].
  static String? minLength(
    String? value,
    int min, {
    required String message,
    bool allowEmpty = false,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    if (trimmed.length < min) {
      return message;
    }
    return null;
  }

  /// Fails if trimmed [value] exceeds [max] characters.
  static String? maxLength(String? value, int max, {required String message}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > max) {
      return message;
    }
    return null;
  }

  /// Validates an email address.
  static String? email(
    String? value, {
    required String message,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    return _emailRegex.hasMatch(trimmed) ? null : message;
  }

  /// Validates a 10-digit Nepali mobile number starting with `9`.
  static String? nepaliMobile(
    String? value, {
    required String message,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    return _nepaliMobileRegex.hasMatch(trimmed) ? null : message;
  }

  /// Validates that [value] parses as a finite number.
  static String? numeric(
    String? value, {
    required String message,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    final parsed = double.tryParse(trimmed.replaceAll(',', ''));
    if (parsed == null || !parsed.isFinite) {
      return message;
    }
    return null;
  }

  /// Validates that [value] parses as a number strictly greater than zero.
  static String? positiveAmount(
    String? value, {
    required String message,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    final parsed = double.tryParse(trimmed.replaceAll(',', ''));
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      return message;
    }
    return null;
  }

  /// Validates an integer age within [[min], [max]] (default `0` to `120`).
  static String? ageRange(
    String? value, {
    required String message,
    int min = 0,
    int max = 120,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    final age = int.tryParse(trimmed);
    if (age == null || age < min || age > max) {
      return message;
    }
    return null;
  }

  /// Validates a 9-digit Nepal PAN number.
  static String? panNumber(
    String? value, {
    required String message,
    bool allowEmpty = true,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    return _panRegex.hasMatch(trimmed) ? null : message;
  }

  /// Validates a 6-digit numeric OTP code.
  static String? otp6(
    String? value, {
    required String message,
    bool allowEmpty = false,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return allowEmpty ? null : message;
    }
    return _otp6Regex.hasMatch(trimmed) ? null : message;
  }

  /// Runs [validators] in order and returns the first non-null error message.
  static String? compose(
    String? value,
    List<String? Function(String?)> validators,
  ) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  }
}
