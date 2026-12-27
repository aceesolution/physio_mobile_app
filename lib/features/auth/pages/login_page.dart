import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/auth_brand_header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.onSubmit,
    this.clinicName = 'CTC Physiotherapy',
    this.monogram = 'CTC',
    this.heading = 'Sign in',
    this.subheading = 'Sign in with your email and password',
    this.emailLabel = 'Email',
    this.emailHint = 'name@email.com',
    this.emailRequiredError = 'Please enter your email address.',
    this.emailInvalidError = 'Please enter a valid email address.',
    this.passwordLabel = 'Password',
    this.passwordHint = 'Enter your password',
    this.passwordRequiredError = 'Please enter your password.',
    this.showPasswordTooltip = 'Show password',
    this.hidePasswordTooltip = 'Hide password',
    this.forgotPasswordLabel = 'Forgot password?',
    this.submitLabel = 'Sign in',
    this.onForgotPassword,
    this.tagline,
    this.brandLogo,
    this.emailHelperText,
    this.footerNote,
    this.initialEmail,
    this.isSubmitting = false,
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
  final String emailLabel;
  final String emailHint;
  final String? emailHelperText;
  final String emailRequiredError;
  final String emailInvalidError;
  final String passwordLabel;
  final String passwordHint;
  final String passwordRequiredError;
  final String showPasswordTooltip;
  final String hidePasswordTooltip;
  final String forgotPasswordLabel;
  final String submitLabel;
  final VoidCallback? onForgotPassword;
  final String? footerNote;
  final String? initialEmail;
  final bool isSubmitting;
  final String? errorMessage;
  final Widget? banner;
  final void Function(String email, String password) onSubmit;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordFocusNode = FocusNode();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(_emailController.text.trim(), _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final screen = context.screenSize;
    final hasError =
        widget.errorMessage != null && widget.errorMessage!.isNotEmpty;
    final cardPadding = screen.isCompact ? AppSpacing.s16 : AppSpacing.s24;

    return AppScaffold(
      usePagePadding: false,
      banner: widget.banner,
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final verticalGap = screen.adaptiveSpacing(AppSpacing.s24);
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.s24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.s24 * 2).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AuthBrandHeader(
                        clinicName: widget.clinicName,
                        monogram: widget.monogram,
                        tagline: widget.tagline,
                        logo: widget.brandLogo,
                      ),
                      SizedBox(height: verticalGap),
                      AppCard(
                        padding: EdgeInsets.all(cardPadding),
                        child: AutofillGroup(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  widget.heading,
                                  style:
                                      (textTheme.headlineMedium ??
                                              const TextStyle())
                                          .copyWith(color: colors.textPrimary),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  widget.subheading,
                                  style:
                                      (textTheme.bodyMedium ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                ),
                                if (hasError) ...<Widget>[
                                  const SizedBox(height: AppSpacing.s16),
                                  AppBanner(
                                    title: widget.errorMessage!,
                                    tone: StatusTone.danger,
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.s20),
                                AppTextField(
                                  controller: _emailController,
                                  label: widget.emailLabel,
                                  hintText: widget.emailHint,
                                  helperText: widget.emailHelperText,
                                  enabled: !widget.isSubmitting,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const <String>[
                                    AutofillHints.email,
                                  ],
                                  inputFormatters: [
                                    AppInputFormatters.noLeadingSpace(),
                                  ],
                                  prefixIcon: const Icon(
                                    Icons.mail_outline_rounded,
                                    size: AppSpacing.iconMd,
                                  ),
                                  validator: (value) => Validators.compose(
                                    value,
                                    <String? Function(String?)>[
                                      (v) => Validators.required(
                                        v,
                                        message: widget.emailRequiredError,
                                      ),
                                      (v) => Validators.email(
                                        v,
                                        allowEmpty: false,
                                        message: widget.emailInvalidError,
                                      ),
                                    ],
                                  ),
                                  onSubmitted: (_) =>
                                      _passwordFocusNode.requestFocus(),
                                ),
                                const SizedBox(height: AppSpacing.s16),
                                AppPasswordField(
                                  controller: _passwordController,
                                  focusNode: _passwordFocusNode,
                                  label: widget.passwordLabel,
                                  hintText: widget.passwordHint,
                                  showPasswordTooltip:
                                      widget.showPasswordTooltip,
                                  hidePasswordTooltip:
                                      widget.hidePasswordTooltip,
                                  enabled: !widget.isSubmitting,
                                  textInputAction: TextInputAction.done,
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                    size: AppSpacing.iconMd,
                                  ),
                                  validator: (value) => Validators.required(
                                    value,
                                    message: widget.passwordRequiredError,
                                  ),
                                  onSubmitted: (_) => _handleSubmit(),
                                ),
                                if (widget.forgotPasswordLabel.isNotEmpty)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: widget.isSubmitting
                                          ? null
                                          : () =>
                                                widget.onForgotPassword?.call(),
                                      style: TextButton.styleFrom(
                                        foregroundColor: colors.brandPrimary,
                                        minimumSize: const Size(
                                          AppSpacing.minTouchTarget,
                                          AppSpacing.minTouchTarget,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s4,
                                        ),
                                        tapTargetSize:
                                            MaterialTapTargetSize.padded,
                                      ),
                                      child: Text(
                                        widget.forgotPasswordLabel,
                                        style:
                                            (textTheme.labelLarge ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: widget.isSubmitting
                                                      ? colors.textSubtle
                                                      : colors.brandPrimary,
                                                ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: AppSpacing.s12),
                                AppButton(
                                  label: widget.submitLabel,
                                  variant: AppButtonVariant.primary,
                                  trailingIcon: Icons.arrow_forward_rounded,
                                  isFullWidth: true,
                                  isLoading: widget.isSubmitting,
                                  onPressed: widget.isSubmitting
                                      ? null
                                      : _handleSubmit,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (widget.footerNote != null &&
                          widget.footerNote!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.shield_outlined,
                              size: AppSpacing.iconSm,
                              color: colors.textSubtle,
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            Flexible(
                              child: Text(
                                widget.footerNote!,
                                textAlign: TextAlign.center,
                                style:
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(color: colors.textSubtle),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
