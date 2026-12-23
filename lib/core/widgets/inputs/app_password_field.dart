import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import 'app_text_field.dart';

/// Password input field with an accessible 48x48 dp visibility toggle.
class AppPasswordField extends StatefulWidget {
  /// Creates an [AppPasswordField].
  const AppPasswordField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.autofocus = false,
    this.textInputAction = TextInputAction.done,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    this.showPasswordTooltip,
    this.hidePasswordTooltip,
    this.prefixIcon,
    this.autofillHints = const <String>[AutofillHints.password],
    super.key,
  });

  /// Optional controller.
  final TextEditingController? controller;

  /// Initial text when [controller] is omitted.
  final String? initialValue;

  /// Static label above the input.
  final String? label;

  /// Placeholder hint text.
  final String? hintText;

  /// Supporting helper text.
  final String? helperText;

  /// External error message.
  final String? errorText;

  /// Marks the field required with an asterisk.
  final bool isRequired;

  /// Enables editing when true.
  final bool enabled;

  /// Focuses automatically on mount when true.
  final bool autofocus;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Optional form validator.
  final FormFieldValidator<String>? validator;

  /// Auto-validation timing.
  final AutovalidateMode? autovalidateMode;

  /// Value change callback.
  final ValueChanged<String>? onChanged;

  /// Keyboard submit callback.
  final ValueChanged<String>? onSubmitted;

  /// Tooltip shown when password is hidden.
  final String? showPasswordTooltip;

  /// Tooltip shown when password is visible.
  final String? hidePasswordTooltip;

  /// Optional leading icon inside the password input (e.g. a lock icon).
  final Widget? prefixIcon;

  /// Autofill hints (defaults to password).
  final Iterable<String>? autofillHints;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final tooltip = _obscure
        ? widget.showPasswordTooltip
        : widget.hidePasswordTooltip;

    return AppTextField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      isRequired: widget.isRequired,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      obscureText: _obscure,
      maxLines: 1,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      focusNode: widget.focusNode,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: widget.autofillHints,
      prefixIcon: widget.prefixIcon,
      suffixIcon: IconButton(
        onPressed: widget.enabled
            ? () => setState(() => _obscure = !_obscure)
            : null,
        tooltip: tooltip,
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: AppSpacing.iconMd,
        ),
      ),
    );
  }
}
