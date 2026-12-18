import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Standard single-line or multi-line text input with a static label above the
/// field, 52 dp minimum height, 16 dp input text, and brand focus styling.
class AppTextField extends StatefulWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.showCounter = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.focusNode,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.prefixIcon,
    this.prefix,
    this.prefixText,
    this.suffixIcon,
    this.suffix,
    this.textStyle,
    this.textAlign = TextAlign.start,
    super.key,
  });

  /// Optional controller; when omitted, an internal controller is managed.
  final TextEditingController? controller;

  /// Initial text used only when [controller] is null.
  final String? initialValue;

  /// Static label rendered above the field (never floating).
  final String? label;

  /// Placeholder text displayed when empty.
  final String? hintText;

  /// Supporting text displayed beneath the field when no error is active.
  final String? helperText;

  /// External error message rendered in the clinical danger tone.
  final String? errorText;

  /// Appends a clinical danger asterisk after [label] when true.
  final bool isRequired;

  /// Disables editing and dims the field when false.
  final bool enabled;

  /// Prevents keyboard input while keeping tap interactions active.
  final bool readOnly;

  /// Masks entered characters when true.
  final bool obscureText;

  /// Requests focus automatically on mount when true.
  final bool autofocus;

  /// Maximum lines; defaults to `1`.
  final int? maxLines;

  /// Minimum lines for multi-line inputs.
  final int? minLines;

  /// Optional maximum character count.
  final int? maxLength;

  /// Displays the `0/N` character counter when [maxLength] is set.
  final bool showCounter;

  /// Soft keyboard layout hint.
  final TextInputType? keyboardType;

  /// Action button displayed on the soft keyboard.
  final TextInputAction? textInputAction;

  /// Capitalization behavior for typed text.
  final TextCapitalization textCapitalization;

  /// Input formatters applied to typed and pasted text.
  final List<TextInputFormatter>? inputFormatters;

  /// Platform autofill hints.
  final Iterable<String>? autofillHints;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Optional validator invoked when inside a [Form].
  final FormFieldValidator<String>? validator;

  /// Controls when [validator] executes automatically.
  final AutovalidateMode? autovalidateMode;

  /// Called whenever the field value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the input surface is tapped.
  final VoidCallback? onTap;

  /// Optional leading icon inside the field.
  final Widget? prefixIcon;

  /// Optional inline prefix widget.
  final Widget? prefix;

  /// Optional static prefix text (e.g. phone country code or currency).
  final String? prefixText;

  /// Optional trailing icon or action widget inside the field.
  final Widget? suffixIcon;

  /// Optional inline suffix widget.
  final Widget? suffix;

  /// Optional style override for input text (e.g. tabular numeric figures).
  final TextStyle? textStyle;

  /// Horizontal alignment of input text.
  final TextAlign textAlign;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (widget.controller == null && _internalController == null) {
        _internalController = TextEditingController(
          text: oldWidget.controller?.text ?? widget.initialValue,
        );
      } else if (widget.controller != null && _internalController != null) {
        _internalController!.dispose();
        _internalController = null;
      }
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (widget.focusNode == null && _internalFocusNode == null) {
        _internalFocusNode = FocusNode();
      } else if (widget.focusNode != null && _internalFocusNode != null) {
        _internalFocusNode!.dispose();
        _internalFocusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChange);
      _hasFocus = _effectiveFocusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    _internalController?.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_hasFocus != _effectiveFocusNode.hasFocus) {
      setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasExternalError =
        widget.errorText != null && widget.errorText!.isNotEmpty;

    final baseInputStyle =
        (widget.textStyle ?? textTheme.bodyLarge ?? const TextStyle()).copyWith(
          fontSize: 16,
          color: widget.enabled ? colors.textPrimary : colors.textSubtle,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          _FieldLabel(
            label: widget.label!,
            isRequired: widget.isRequired,
            enabled: widget.enabled,
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
            boxShadow: _hasFocus && widget.enabled && !hasExternalError
                ? <BoxShadow>[
                    BoxShadow(
                      color: colors.brandFocusRing,
                      blurRadius: 0,
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: TextFormField(
            controller: _effectiveController,
            focusNode: _effectiveFocusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            obscureText: widget.obscureText,
            autofocus: widget.autofocus,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            minLines: widget.obscureText ? 1 : widget.minLines,
            maxLength: widget.maxLength,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            inputFormatters: widget.inputFormatters,
            autofillHints: widget.autofillHints,
            validator: widget.validator,
            autovalidateMode: widget.autovalidateMode,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onTap: widget.onTap,
            textAlign: widget.textAlign,
            style: baseInputStyle,
            buildCounter: widget.showCounter
                ? null
                : (
                    _, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) => null,
            decoration: InputDecoration(
              hintText: widget.hintText,
              helperText: hasExternalError ? null : widget.helperText,
              helperMaxLines: 2,
              errorText: hasExternalError ? widget.errorText : null,
              errorMaxLines: 2,
              fillColor: widget.enabled
                  ? colors.surface
                  : colors.hoverSecondary,
              prefixIcon: widget.prefixIcon,
              prefix: widget.prefix,
              prefixText: widget.prefixText != null
                  ? '${widget.prefixText} '
                  : null,
              prefixStyle: baseInputStyle.copyWith(color: colors.textSecondary),
              suffixIcon: widget.suffixIcon,
              suffix: widget.suffix,
            ),
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    required this.isRequired,
    required this.enabled,
  });

  final String label;
  final bool isRequired;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle =
        (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
          color: enabled ? colors.textPrimary : colors.textSubtle,
        );

    return Text.rich(
      TextSpan(
        text: label,
        style: labelStyle,
        children: isRequired
            ? <InlineSpan>[
                TextSpan(
                  text: ' *',
                  style: labelStyle.copyWith(color: colors.danger.text),
                ),
              ]
            : const <InlineSpan>[],
      ),
    );
  }
}
