import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../utils/debouncer.dart';
import 'app_text_field.dart';

/// Debounced search input with clear button and inline loading indicator.
class AppSearchField extends StatefulWidget {
  /// Creates an [AppSearchField].
  const AppSearchField({
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.clearTooltip,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.isLoading = false,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    super.key,
  });

  /// Optional controller; an internal controller is created when null.
  final TextEditingController? controller;

  /// Initial query text when [controller] is omitted.
  final String? initialValue;

  /// Optional label rendered above the search bar.
  final String? label;

  /// Localized search placeholder.
  final String? hintText;

  /// Localized tooltip for the clear icon button.
  final String? clearTooltip;

  /// Delay before firing [onChanged] after typing stops.
  final Duration debounceDuration;

  /// Shows a compact loading indicator in the trailing slot when true.
  final bool isLoading;

  /// Enables input when true.
  final bool enabled;

  /// Requests focus on mount when true.
  final bool autofocus;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Called after [debounceDuration] when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called immediately when the keyboard search action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user taps the clear button.
  final VoidCallback? onClear;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _internalController;
  late final Debouncer _debouncer;
  bool _hasText = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    _debouncer = Debouncer(duration: widget.debounceDuration);
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialValue);
    }
    _hasText = _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_syncHasText);
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _syncHasText,
      );
      if (widget.controller == null && _internalController == null) {
        _internalController = TextEditingController(
          text: oldWidget.controller?.text ?? widget.initialValue,
        );
      } else if (widget.controller != null && _internalController != null) {
        _internalController!.dispose();
        _internalController = null;
      }
      _effectiveController.addListener(_syncHasText);
      _hasText = _effectiveController.text.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_syncHasText);
    _internalController?.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _syncHasText() {
    final nextHasText = _effectiveController.text.isNotEmpty;
    if (_hasText != nextHasText) {
      setState(() => _hasText = nextHasText);
    }
  }

  void _handleChanged(String value) {
    _debouncer.run(() => widget.onChanged?.call(value));
  }

  void _handleClear() {
    _debouncer.cancel();
    _effectiveController.clear();
    widget.onClear?.call();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    Widget? suffixIcon;
    if (widget.isLoading) {
      suffixIcon = Padding(
        padding: const EdgeInsets.all(AppSpacing.s12),
        child: SizedBox.square(
          dimension: AppSpacing.iconMd,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(colors.brandPrimary),
          ),
        ),
      );
    } else if (_hasText && widget.enabled) {
      suffixIcon = IconButton(
        onPressed: _handleClear,
        tooltip: widget.clearTooltip,
        constraints: const BoxConstraints(
          minWidth: AppSpacing.minTouchTarget,
          minHeight: AppSpacing.minTouchTarget,
        ),
        icon: const Icon(Icons.close_rounded, size: AppSpacing.iconMd),
      );
    }

    return AppTextField(
      controller: _effectiveController,
      label: widget.label,
      hintText: widget.hintText,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      onChanged: _handleChanged,
      onSubmitted: (value) {
        _debouncer.cancel();
        widget.onSubmitted?.call(value);
      },
      prefixIcon: const Icon(Icons.search_rounded, size: AppSpacing.iconMd),
      suffixIcon: suffixIcon,
    );
  }
}
