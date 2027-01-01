import 'package:flutter/material.dart';

import '../localization/app_strings.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/services/token_storage.dart';
import '../../core/widgets/widgets.dart';
import '../../features/auth/data/auth_api_service.dart';
import '../../features/auth/pages/forgot_password_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/auth/pages/otp_verify_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.authenticatedChild,
    this.isAuthenticated = false,
    this.authApiService,
    this.tokenStorage,
    this.onLoginSuccess,
    super.key,
  });

  final Widget authenticatedChild;
  final bool isAuthenticated;
  final AuthApiService? authApiService;
  final TokenStorage? tokenStorage;
  final ValueChanged<OtpVerifyResult>? onLoginSuccess;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const _loginFallbackError = 'Unable to sign in. Please try again.';
  static const _otpSentFallback = 'Verification code sent to your email.';
  static const _sendOtpFallbackError =
      'Unable to send verification code. Please try again.';

  late final AuthApiService _authApi;
  late final TokenStorage _tokenStorage;
  late bool _isAuthenticated;
  bool _isCheckingSession = true;
  bool _isSubmitting = false;
  String? _loginError;

  @override
  void initState() {
    super.initState();
    _tokenStorage = widget.tokenStorage ?? TokenStorage.instance;
    _authApi =
        widget.authApiService ?? AuthApiService(tokenStorage: _tokenStorage);
    ApiClient.onSessionExpired = _handleSessionExpired;
    _isAuthenticated = widget.isAuthenticated;
    if (_isAuthenticated) {
      _isCheckingSession = false;
    } else {
      _tryAutoLogin();
    }
  }

  @override
  void dispose() {
    if (ApiClient.onSessionExpired == _handleSessionExpired) {
      ApiClient.onSessionExpired = null;
    }
    super.dispose();
  }

  void _handleSessionExpired() {
    if (!mounted) return;
    setState(() {
      _isAuthenticated = false;
      _isCheckingSession = false;
      _isSubmitting = false;
    });
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _tryAutoLogin() async {
    final session = await _tokenStorage.readSession();
    if (!mounted) return;

    if (session != null) {
      ApiClient.refreshToken = session.refreshToken;
      final isExpired =
          session.expiresAt != null &&
          !DateTime.now().isBefore(session.expiresAt!);
      if (!isExpired) {
        ApiClient.sessionToken = session.accessToken;
        setState(() {
          _isAuthenticated = true;
          _isCheckingSession = false;
        });
        return;
      }

      if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
        final refreshed = await _authApi.refreshSession();
        if (!mounted) return;
        if (refreshed) {
          setState(() {
            _isAuthenticated = true;
            _isCheckingSession = false;
          });
          return;
        }
      } else {
        await _tokenStorage.clearTokens();
      }
    }

    if (!mounted) return;
    setState(() => _isCheckingSession = false);
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isAuthenticated != widget.isAuthenticated) {
      _isAuthenticated = widget.isAuthenticated;
    }
  }

  void _completeSignIn() {
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isAuthenticated = true;
    });
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _handleLogin(String email, String password) async {
    setState(() {
      _isSubmitting = true;
      _loginError = null;
    });

    try {
      final result = await _authApi.passwordLogin(
        email: email,
        password: password,
      );
      if (!mounted) return;
      if (result.message != null && result.message!.isNotEmpty) {
        AppSnackbar.success(context, message: result.message!);
      }
      widget.onLoginSuccess?.call(result);
      _completeSignIn();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _loginError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _loginError = _loginFallbackError;
      });
    }
  }

  Future<void> _openForgotPassword() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _ForgotPasswordRouteHost(
          authApi: _authApi,
          otpSentFallback: _otpSentFallback,
          sendOtpFallbackError: _sendOtpFallbackError,
          onOtpVerified: _completeSignIn,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSession) {
      return const AppScaffold(body: AppLoader());
    }
    if (_isAuthenticated) {
      return widget.authenticatedChild;
    }

    final s = AppStrings.of(context);
    return LoginPage(
      heading: s.signIn,
      subheading: s.signInSubheading,
      emailLabel: s.email,
      emailHint: s.emailHint,
      emailRequiredError: s.emailRequiredError,
      emailInvalidError: s.emailInvalidError,
      passwordLabel: s.password,
      passwordHint: s.passwordHint,
      passwordRequiredError: s.passwordRequiredError,
      showPasswordTooltip: s.showPassword,
      hidePasswordTooltip: s.hidePassword,
      forgotPasswordLabel: s.forgotPasswordQuestion,
      submitLabel: s.signIn,
      isSubmitting: _isSubmitting,
      errorMessage: _loginError,
      onSubmit: _handleLogin,
      onForgotPassword: _openForgotPassword,
    );
  }
}

class _ForgotPasswordRouteHost extends StatefulWidget {
  const _ForgotPasswordRouteHost({
    required this.authApi,
    required this.otpSentFallback,
    required this.sendOtpFallbackError,
    required this.onOtpVerified,
  });

  final AuthApiService authApi;
  final String otpSentFallback;
  final String sendOtpFallbackError;
  final VoidCallback onOtpVerified;

  @override
  State<_ForgotPasswordRouteHost> createState() =>
      _ForgotPasswordRouteHostState();
}

class _ForgotPasswordRouteHostState extends State<_ForgotPasswordRouteHost> {
  bool _isSending = false;
  String? _errorMessage;

  Future<void> _handleSendCode(String email) async {
    setState(() {
      _isSending = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.authApi.sendOtp(email: email);
      if (!mounted) return;
      setState(() => _isSending = false);
      AppSnackbar.success(
        context,
        message: result.message ?? widget.otpSentFallback,
      );
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => _ForgotOtpRouteHost(
            authApi: widget.authApi,
            email: email,
            otpSentFallback: widget.otpSentFallback,
            sendOtpFallbackError: widget.sendOtpFallbackError,
            onOtpVerified: widget.onOtpVerified,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _errorMessage = widget.sendOtpFallbackError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return ForgotPasswordPage(
      heading: s.forgotPasswordTitle,
      subheading: s.forgotPasswordSubheading,
      emailLabel: s.email,
      emailHint: s.emailHint,
      emailRequiredError: s.emailRequiredError,
      emailInvalidError: s.emailInvalidError,
      sendCodeLabel: s.sendCode,
      backLabel: s.backToSignIn,
      isSubmitting: _isSending,
      errorMessage: _errorMessage,
      onSendCode: _handleSendCode,
      onBack: () => Navigator.of(context).maybePop(),
    );
  }
}

class _ForgotOtpRouteHost extends StatefulWidget {
  const _ForgotOtpRouteHost({
    required this.authApi,
    required this.email,
    required this.otpSentFallback,
    required this.sendOtpFallbackError,
    required this.onOtpVerified,
  });

  final AuthApiService authApi;
  final String email;
  final String otpSentFallback;
  final String sendOtpFallbackError;
  final VoidCallback onOtpVerified;

  @override
  State<_ForgotOtpRouteHost> createState() => _ForgotOtpRouteHostState();
}

class _ForgotOtpRouteHostState extends State<_ForgotOtpRouteHost> {
  bool _isResending = false;
  String? _errorMessage;

  Future<void> _handleResend() async {
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.authApi.sendOtp(email: widget.email);
      if (!mounted) return;
      setState(() => _isResending = false);
      AppSnackbar.success(
        context,
        message: result.message ?? widget.otpSentFallback,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isResending = false;
        _errorMessage = widget.sendOtpFallbackError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return OtpVerifyPage(
      heading: s.verifyCodeTitle,
      subheading: s.verifyCodeSubheading,
      codeLabel: s.verificationCode,
      codeRequiredError: s.codeRequiredError,
      codeInvalidError: s.codeRequiredError,
      submitLabel: s.verify,
      resendLabel: s.resendCode,
      backLabel: s.backToSignIn,
      destinationLabel: widget.email,
      isResending: _isResending,
      errorMessage: _errorMessage,
      onSubmit: (_) => widget.onOtpVerified(),
      onResend: _handleResend,
      onBack: () => Navigator.of(context).maybePop(),
    );
  }
}
