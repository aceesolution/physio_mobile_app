import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';

/// Six-box numeric OTP verification input built purely with Flutter widgets.
///
/// Supports auto-advance, backspace navigation to the previous box, multi-digit
/// paste/SMS autofill distribution, and clinical error styling.
class AppOtpField extends StatefulWidget {
  /// Creates an [AppOtpField].
  const AppOtpField({
    this.length = 6,
    this.controller,
    this.label,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
    super.key,
  });

  /// Number of single-digit OTP boxes (defaults to `6`).
  final int length;

  /// Optional external controller synchronized with the combined OTP value.
  final TextEditingController? controller;

  /// Optional label displayed above the OTP boxes.
  final String? label;

  /// External error message rendered beneath the boxes.
  final String? errorText;

  /// Supporting text displayed beneath the boxes when no error is active.
  final String? helperText;

  /// Enables typing and focus when true.
  final bool enabled;

  /// Automatically focuses the first box on mount when true.
  final bool autofocus;

  /// Called on every change with the combined digits string.
  final ValueChanged<String>? onChanged;

  /// Called when all [length] digits have been entered.
  final ValueChanged<String>? onCompleted;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _initBoxes();
    widget.controller?.addListener(_syncFromExternalController);
    if (widget.controller != null && widget.controller!.text.isNotEmpty) {
      _applyFullString(widget.controller!.text, notify: false);
    }
  }

  void _initBoxes() {
    _controllers = List<TextEditingController>.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _focusNodes = List<FocusNode>.generate(widget.length, (_) => FocusNode());
    for (final node in _focusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(covariant AppOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_syncFromExternalController);
      widget.controller?.addListener(_syncFromExternalController);
      if (widget.controller != null) {
        _applyFullString(widget.controller!.text, notify: false);
      }
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_syncFromExternalController);
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _syncFromExternalController() {
    if (_isSyncing || widget.controller == null) return;
    final target = widget.controller!.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (target != _combinedCode()) {
      _applyFullString(target, notify: false);
    }
  }

  String _combinedCode() => _controllers.map((c) => c.text).join();

  void _notifyChange() {
    final code = _combinedCode();
    _isSyncing = true;
    if (widget.controller != null && widget.controller!.text != code) {
      widget.controller!.text = code;
    }
    _isSyncing = false;

    widget.onChanged?.call(code);
    if (code.length == widget.length) {
      widget.onCompleted?.call(code);
    }
  }

  void _applyFullString(String raw, {bool notify = true}) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    for (var i = 0; i < widget.length; i++) {
      final char = i < digits.length ? digits[i] : '';
      _controllers[i].value = TextEditingValue(
        text: char,
        selection: TextSelection.collapsed(offset: char.length),
      );
    }
    if (notify) {
      final targetIndex = digits.length >= widget.length
          ? widget.length - 1
          : digits.length;
      if (targetIndex < widget.length && mounted) {
        _focusNodes[targetIndex].requestFocus();
      }
      _notifyChange();
    }
  }

  void _handleBoxChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 1) {
      // Full code pasted or autofilled.
      if (digits.length >= widget.length) {
        _applyFullString(digits);
      } else {
        for (
          var offset = 0;
          offset < digits.length && index + offset < widget.length;
          offset++
        ) {
          final char = digits[offset];
          _controllers[index + offset].value = TextEditingValue(
            text: char,
            selection: const TextSelection.collapsed(offset: 1),
          );
        }
        final next = (index + digits.length).clamp(0, widget.length - 1);
        _focusNodes[next].requestFocus();
        _notifyChange();
      }
      return;
    }

    if (digits.length == 1) {
      _controllers[index].value = TextEditingValue(
        text: digits,
        selection: const TextSelection.collapsed(offset: 1),
      );
      if (index + 1 < widget.length) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    _notifyChange();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _notifyChange();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(
            widget.label!,
            style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
              color: widget.enabled ? colors.textPrimary : colors.textSubtle,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        Row(
          children: List<Widget>.generate(widget.length, (index) {
            final isFocused = _focusNodes[index].hasFocus;
            final borderColor = hasError
                ? colors.danger.text
                : (isFocused ? colors.brandPrimary : colors.inputBorder);

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index < widget.length - 1 ? 6 : 0,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.inputHeight,
                  ),
                  decoration: BoxDecoration(
                    color: widget.enabled
                        ? colors.surface
                        : colors.hoverSecondary,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusControl,
                    ),
                    border: Border.all(
                      color: borderColor,
                      width: isFocused || hasError ? 1.5 : 1,
                    ),
                    boxShadow: isFocused && !hasError
                        ? <BoxShadow>[
                            BoxShadow(
                              color: colors.brandFocusRing,
                              blurRadius: 0,
                              spreadRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                  child: Focus(
                    onKeyEvent: (_, event) => _handleKeyEvent(index, event),
                    child: Center(
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        enabled: widget.enabled,
                        autofocus: widget.autofocus && index == 0,
                        keyboardType: TextInputType.number,
                        textInputAction: index == widget.length - 1
                            ? TextInputAction.done
                            : TextInputAction.next,
                        textAlign: TextAlign.center,
                        autofillHints: index == 0
                            ? const <String>[AutofillHints.oneTimeCode]
                            : null,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTextStyles.tabular(
                          (textTheme.headlineSmall ?? const TextStyle())
                              .copyWith(
                                fontSize: 18,
                                color: widget.enabled
                                    ? colors.textPrimary
                                    : colors.textSubtle,
                              ),
                        ),
                        onChanged: (value) => _handleBoxChanged(index, value),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          filled: false,
                          constraints: BoxConstraints(
                            minHeight: AppSpacing.minTouchTarget,
                          ),
                          contentPadding: EdgeInsets.zero,
                          counterText: '',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          Text(
            widget.errorText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.danger.text,
            ),
          ),
        ] else if (widget.helperText != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          Text(
            widget.helperText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
