import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/auth_page_shell.dart';

class OtpVerifyPage extends StatefulWidget {
  const OtpVerifyPage({
    required this.onSubmit,
    this.clinicName = 'CTC Physiotherapy',
    this.monogram = 'CTC',
    this.heading = 'Verify code',
    this.subheading = 'Enter the 6-digit code sent to',
    this.codeLabel = 'Verification code',
    this.codeRequiredError = 'Please enter all 6 digits of the code.',
    this.codeInvalidError = 'Please enter all 6 digits of the code.',
    this.submitLabel = 'Verify',
    this.resendLabel = 'Resend code',
    this.backLabel = 'Back to sign in',
    this.tagline,
    this.brandLogo,
    this.destinationLabel,
    this.codeHelperText,
    this.codeLength = 6,
    this.onResend,
    this.onBack,
    this.footerNote,
    this.isSubmitting = false,
    this.isResending = false,
    this.autofocus = false,
    this.errorMessage,
    this.banner,
    super.key,
  });

  final String clinicName;
  final String? monogram;
  final String? tagline;
  final Widget? brandLogo;
  final String heading;
  final String subheading;
  final String? destinationLabel;
  final String codeLabel;
  final String? codeHelperText;
  final int codeLength;
  final String codeRequiredError;
  final String codeInvalidError;
  final String submitLabel;
  final String? resendLabel;
  final String? backLabel;
  final String? footerNote;
  final bool isSubmitting;
  final bool isResending;
  final bool autofocus;
  final String? errorMessage;
  final Widget? banner;
  final ValueChanged<String> onSubmit;
  final VoidCallback? onResend;
  final VoidCallback? onBack;

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final _codeController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String? _validateCode(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return widget.codeRequiredError;
    }
    if (widget.codeLength == 6) {
      return Validators.otp6(
        trimmed,
        message: widget.codeInvalidError,
        allowEmpty: false,
      );
    }
    final pattern = RegExp('^[0-9]{${widget.codeLength}}\$');
    return pattern.hasMatch(trimmed) ? null : widget.codeInvalidError;
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (widget.isSubmitting || widget.isResending) return;
    final error = _validateCode(_codeController.text);
    if (error != null) {
      setState(() => _localError = error);
      return;
    }
    setState(() => _localError = null);
    widget.onSubmit(_codeController.text.trim());
  }

  void _handleResend() {
    context.hideKeyboard();
    if (widget.isSubmitting || widget.isResending || widget.onResend == null) {
      return;
    }
    setState(() => _localError = null);
    _codeController.clear();
    widget.onResend!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;
    final hasDestination =
        widget.destinationLabel != null && widget.destinationLabel!.isNotEmpty;
    final hasResend =
        widget.resendLabel != null &&
        widget.resendLabel!.isNotEmpty &&
        widget.onResend != null;
    final hasBack =
        widget.backLabel != null &&
        widget.backLabel!.isNotEmpty &&
        widget.onBack != null;
    final isBusy = widget.isSubmitting || widget.isResending;

    return AuthPageShell(
      clinicName: widget.clinicName,
      monogram: widget.monogram,
      tagline: widget.tagline,
      brandLogo: widget.brandLogo,
      banner: widget.banner,
      footerNote: widget.footerNote,
      belowCard: hasBack
          ? AppButton(
              label: widget.backLabel!,
              variant: AppButtonVariant.tertiary,
              leadingIcon: Icons.arrow_back_rounded,
              isFullWidth: true,
              onPressed: isBusy ? null : widget.onBack,
            )
          : null,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.heading,
              style: (textTheme.headlineMedium ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              widget.subheading,
              style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (hasDestination) ...<Widget>[
              const SizedBox(height: AppSpacing.s4),
              Text(
                widget.destinationLabel!,
                style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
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
            const SizedBox(height: AppSpacing.s20),
            AppOtpField(
              length: widget.codeLength,
              controller: _codeController,
              label: widget.codeLabel,
              helperText: widget.codeHelperText,
              errorText: _localError,
              enabled: !isBusy,
              autofocus: widget.autofocus,
              onChanged: (_) {
                if (_localError != null) {
                  setState(() => _localError = null);
                }
              },
              onCompleted: (_) => _handleSubmit(),
            ),
            const SizedBox(height: AppSpacing.s20),
            AppButton(
              label: widget.submitLabel,
              variant: AppButtonVariant.primary,
              trailingIcon: Icons.arrow_forward_rounded,
              isFullWidth: true,
              isLoading: widget.isSubmitting,
              onPressed: isBusy ? null : _handleSubmit,
            ),
            if (hasResend) ...<Widget>[
              const SizedBox(height: AppSpacing.s8),
              AppButton(
                label: widget.resendLabel!,
                variant: AppButtonVariant.tertiary,
                isFullWidth: true,
                isLoading: widget.isResending,
                onPressed: isBusy ? null : _handleResend,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
