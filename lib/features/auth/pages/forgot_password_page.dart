import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/auth_page_shell.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.onSendCode,
    this.clinicName = 'CTC Physiotherapy',
    this.monogram = 'CTC',
    this.heading = 'Forgot password',
    this.subheading =
        'Enter your email and we will send you a verification code.',
    this.emailLabel = 'Email',
    this.emailHint = 'name@email.com',
    this.emailRequiredError = 'Please enter your email address.',
    this.emailInvalidError = 'Please enter a valid email address.',
    this.sendCodeLabel = 'Send code',
    this.backLabel = 'Back to sign in',
    this.tagline,
    this.brandLogo,
    this.emailHelperText,
    this.footerNote,
    this.initialEmail,
    this.isSubmitting = false,
    this.errorMessage,
    this.banner,
    this.onBack,
    super.key,
  });

  final String clinicName;
  final String? monogram;
  final String? tagline;
  final Widget? brandLogo;
  final String heading;
  final String subheading;
  final String emailLabel;
  final String emailHint;
  final String? emailHelperText;
  final String emailRequiredError;
  final String emailInvalidError;
  final String sendCodeLabel;
  final String? backLabel;
  final String? footerNote;
  final String? initialEmail;
  final bool isSubmitting;
  final String? errorMessage;
  final Widget? banner;
  final ValueChanged<String> onSendCode;
  final VoidCallback? onBack;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSendCode(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;
    final hasBack =
        widget.backLabel != null &&
        widget.backLabel!.isNotEmpty &&
        widget.onBack != null;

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
              onPressed: widget.isSubmitting ? null : widget.onBack,
            )
          : null,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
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
              AppTextField(
                controller: _emailController,
                label: widget.emailLabel,
                hintText: widget.emailHint,
                helperText: widget.emailHelperText,
                enabled: !widget.isSubmitting,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.send,
                autofillHints: const <String>[AutofillHints.email],
                inputFormatters: [AppInputFormatters.noLeadingSpace()],
                prefixIcon: const Icon(
                  Icons.mail_outline_rounded,
                  size: AppSpacing.iconMd,
                ),
                validator: (value) =>
                    Validators.compose(value, <String? Function(String?)>[
                      (v) => Validators.required(
                        v,
                        message: widget.emailRequiredError,
                      ),
                      (v) => Validators.email(
                        v,
                        allowEmpty: false,
                        message: widget.emailInvalidError,
                      ),
                    ]),
                onSubmitted: (_) => _handleSubmit(),
              ),
              const SizedBox(height: AppSpacing.s20),
              AppButton(
                label: widget.sendCodeLabel,
                variant: AppButtonVariant.primary,
                trailingIcon: Icons.arrow_forward_rounded,
                isFullWidth: true,
                isLoading: widget.isSubmitting,
                onPressed: widget.isSubmitting ? null : _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
