import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/widgets/widgets.dart';
import '../../features/auth/data/auth_api_service.dart';
import '../../features/auth/pages/login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.authenticatedChild,
    this.isAuthenticated = false,
    this.authApiService,
    this.onLoginSuccess,
    super.key,
  });

  final Widget authenticatedChild;
  final bool isAuthenticated;
  final AuthApiService? authApiService;
  final ValueChanged<OtpVerifyResult>? onLoginSuccess;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const _loginFallbackError = 'Unable to sign in. Please try again.';

  late final AuthApiService _authApi;
  late bool _isAuthenticated;
  bool _isSubmitting = false;
  String? _loginError;

  @override
  void initState() {
    super.initState();
    _authApi = widget.authApiService ?? AuthApiService();
    _isAuthenticated = widget.isAuthenticated;
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isAuthenticated != widget.isAuthenticated) {
      _isAuthenticated = widget.isAuthenticated;
    }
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
      setState(() {
        _isSubmitting = false;
        _isAuthenticated = true;
      });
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

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated) {
      return widget.authenticatedChild;
    }

    return LoginPage(
      isSubmitting: _isSubmitting,
      errorMessage: _loginError,
      onSubmit: _handleLogin,
    );
  }
}
