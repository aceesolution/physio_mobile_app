import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';

class ChangePasswordTab extends StatefulWidget {
  const ChangePasswordTab({
    this.currentPasswordLabel = 'Current password',
    this.currentPasswordHint = 'Enter current password',
    this.currentPasswordRequiredError = 'Please enter your current password.',
    this.newPasswordLabel = 'New password',
    this.newPasswordHint = 'Enter new password',
    this.newPasswordRequiredError = 'Please enter a new password.',
    this.newPasswordLengthError = 'Password must be at least 8 characters.',
    this.confirmPasswordLabel = 'Confirm new password',
    this.confirmPasswordHint = 'Re-enter new password',
    this.confirmPasswordMismatchError = 'Passwords do not match.',
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
    this.submitLabel = 'Update password',
    this.isSubmitting = false,
    this.errorMessage,
    this.onChangePassword,
    super.key,
  });

  final String currentPasswordLabel;
  final String currentPasswordHint;
  final String currentPasswordRequiredError;
  final String newPasswordLabel;
  final String newPasswordHint;
  final String newPasswordRequiredError;
  final String newPasswordLengthError;
  final String confirmPasswordLabel;
  final String confirmPasswordHint;
  final String confirmPasswordMismatchError;
  final String showPasswordTooltip;
  final String hidePasswordTooltip;
  final String submitLabel;
  final bool isSubmitting;
  final String? errorMessage;
  final void Function(String currentPassword, String newPassword)?
  onChangePassword;

  @override
  State<ChangePasswordTab> createState() => _ChangePasswordTabState();
}

class _ChangePasswordTabState extends State<ChangePasswordTab> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onChangePassword?.call(_currentController.text, _newController.text);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isSubmitting;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s32,
      ),
      child: Form(
        key: _formKey,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const AppBanner(
                title: 'Use at least 8 characters for a strong password.',
                tone: StatusTone.info,
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: hasError
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s16),
                        child: AppBanner(
                          title: widget.errorMessage!,
                          tone: StatusTone.danger,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPasswordField(
                controller: _currentController,
                label: widget.currentPasswordLabel,
                hintText: widget.currentPasswordHint,
                showPasswordTooltip: widget.showPasswordTooltip,
                hidePasswordTooltip: widget.hidePasswordTooltip,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: AppSpacing.iconMd,
                ),
                validator: (v) => Validators.required(
                  v,
                  message: widget.currentPasswordRequiredError,
                ),
                onSubmitted: (_) => _newFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPasswordField(
                controller: _newController,
                focusNode: _newFocus,
                label: widget.newPasswordLabel,
                hintText: widget.newPasswordHint,
                showPasswordTooltip: widget.showPasswordTooltip,
                hidePasswordTooltip: widget.hidePasswordTooltip,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                autofillHints: const <String>[AutofillHints.newPassword],
                prefixIcon: const Icon(
                  Icons.lock_reset_rounded,
                  size: AppSpacing.iconMd,
                ),
                validator: (v) =>
                    Validators.compose(v, <String? Function(String?)>[
                      (val) => Validators.required(
                        val,
                        message: widget.newPasswordRequiredError,
                      ),
                      (val) => Validators.minLength(
                        val,
                        8,
                        message: widget.newPasswordLengthError,
                      ),
                    ]),
                onSubmitted: (_) => _confirmFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPasswordField(
                controller: _confirmController,
                focusNode: _confirmFocus,
                label: widget.confirmPasswordLabel,
                hintText: widget.confirmPasswordHint,
                showPasswordTooltip: widget.showPasswordTooltip,
                hidePasswordTooltip: widget.hidePasswordTooltip,
                enabled: enabled,
                textInputAction: TextInputAction.done,
                autofillHints: const <String>[AutofillHints.newPassword],
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  size: AppSpacing.iconMd,
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return widget.newPasswordRequiredError;
                  }
                  if (v != _newController.text) {
                    return widget.confirmPasswordMismatchError;
                  }
                  return null;
                },
                onSubmitted: (_) => _handleSubmit(),
              ),
              const SizedBox(height: AppSpacing.s20),
              AppButton(
                label: widget.submitLabel,
                variant: AppButtonVariant.primary,
                isFullWidth: true,
                isLoading: widget.isSubmitting,
                onPressed: enabled ? _handleSubmit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
