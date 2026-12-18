import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import '../buttons/app_button.dart';
import '../inputs/app_multiline_field.dart';

/// Modal dialog requiring a typed clinical/audit reason meeting a minimum
/// length (used for cancellations, daybook reopening, or assessment amendments).
class AppReasonDialog extends StatefulWidget {
  /// Creates an [AppReasonDialog].
  const AppReasonDialog({
    required this.title,
    required this.reasonLabel,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.emptyErrorText,
    required this.minLengthErrorText,
    this.message,
    this.reasonHint,
    this.minLength = 5,
    this.maxLength = 300,
    this.isDestructive = false,
    this.enableBlur = true,
    super.key,
  });

  /// Primary dialog title.
  final String title;

  /// Label displayed above the reason text area.
  final String reasonLabel;

  /// Submit button label.
  final String confirmLabel;

  /// Cancel button label.
  final String cancelLabel;

  /// Validation error returned when the reason is blank.
  final String emptyErrorText;

  /// Validation error returned when trimmed length is under [minLength].
  final String minLengthErrorText;

  /// Optional descriptive context above the text field.
  final String? message;

  /// Optional placeholder inside the reason field.
  final String? reasonHint;

  /// Minimum required trimmed character count (defaults to `5`).
  final int minLength;

  /// Maximum allowed character count (defaults to `300`).
  final int maxLength;

  /// Uses [AppButtonVariant.danger] on the submit button when true.
  final bool isDestructive;

  /// Applies a 4 px backdrop blur behind the modal barrier when true.
  final bool enableBlur;

  /// Opens an [AppReasonDialog] and returns the trimmed reason string or `null`
  /// if cancelled.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String reasonLabel,
    required String confirmLabel,
    required String cancelLabel,
    required String emptyErrorText,
    required String minLengthErrorText,
    String? message,
    String? reasonHint,
    int minLength = 5,
    int maxLength = 300,
    bool isDestructive = false,
    bool enableBlur = true,
  }) {
    final colors = context.appColors;
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: colors.scrim,
      builder: (_) => AppReasonDialog(
        title: title,
        reasonLabel: reasonLabel,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        emptyErrorText: emptyErrorText,
        minLengthErrorText: minLengthErrorText,
        message: message,
        reasonHint: reasonHint,
        minLength: minLength,
        maxLength: maxLength,
        isDestructive: isDestructive,
        enableBlur: enableBlur,
      ),
    );
  }

  @override
  State<AppReasonDialog> createState() => _AppReasonDialogState();
}

class _AppReasonDialogState extends State<AppReasonDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = widget.emptyErrorText);
      return;
    }
    if (trimmed.length < widget.minLength) {
      setState(() => _errorText = widget.minLengthErrorText);
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    final content = AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s24,
        AppSpacing.s24,
        AppSpacing.s24 + viewInsets.bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            clipBehavior: Clip.antiAlias,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                border: Border.all(color: colors.border),
                boxShadow: AppElevation.level3,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      widget.title,
                      style: (textTheme.headlineSmall ?? const TextStyle())
                          .copyWith(color: colors.textPrimary),
                    ),
                    if (widget.message != null &&
                        widget.message!.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        widget.message!,
                        style: (textTheme.bodyMedium ?? const TextStyle())
                            .copyWith(color: colors.textSecondary),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s16),
                    AppMultilineField(
                      controller: _controller,
                      label: widget.reasonLabel,
                      hintText: widget.reasonHint,
                      errorText: _errorText,
                      isRequired: true,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: widget.maxLength,
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() => _errorText = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: widget.cancelLabel,
                            variant: AppButtonVariant.secondary,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: AppButton(
                            label: widget.confirmLabel,
                            variant: widget.isDestructive
                                ? AppButtonVariant.danger
                                : AppButtonVariant.primary,
                            onPressed: _submit,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final safe = SafeArea(child: content);
    if (!widget.enableBlur) return safe;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: safe,
    );
  }
}
