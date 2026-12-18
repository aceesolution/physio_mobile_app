import 'package:flutter/material.dart';

import 'app_text_field.dart';

/// Multi-line text area with optional character counter for clinical notes
/// and remarks.
class AppMultilineField extends StatelessWidget {
  /// Creates an [AppMultilineField].
  const AppMultilineField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.showCounter = true,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    super.key,
  });

  /// Optional text controller.
  final TextEditingController? controller;

  /// Initial text when [controller] is null.
  final String? initialValue;

  /// Static label above the text area.
  final String? label;

  /// Placeholder hint text.
  final String? hintText;

  /// Supporting helper text.
  final String? helperText;

  /// External clinical error message.
  final String? errorText;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables editing when true.
  final bool enabled;

  /// Prevents editing when true.
  final bool readOnly;

  /// Minimum visible line count (defaults to `3`).
  final int minLines;

  /// Maximum visible line count before scrolling (defaults to `6`).
  final int maxLines;

  /// Optional character limit.
  final int? maxLength;

  /// Shows the character counter when [maxLength] is set.
  final bool showCounter;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Optional form validator.
  final FormFieldValidator<String>? validator;

  /// Auto-validation timing.
  final AutovalidateMode? autovalidateMode;

  /// Value change callback.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      initialValue: initialValue,
      label: label,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      isRequired: isRequired,
      enabled: enabled,
      readOnly: readOnly,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      showCounter: showCounter && maxLength != null,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      focusNode: focusNode,
      validator: validator,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
    );
  }
}
