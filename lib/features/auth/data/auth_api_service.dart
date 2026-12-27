import 'package:dio/dio.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/services/token_storage.dart';

class OtpSendResult {
  const OtpSendResult({required this.statusCode, this.message, this.data});

  final int statusCode;
  final String? message;
  final dynamic data;
}

class OtpVerifyResult {
  const OtpVerifyResult({
    required this.statusCode,
    this.requires2fa = false,
    this.tempToken,
    this.message,
    this.data,
  });

  final int statusCode;
  final bool requires2fa;
  final String? tempToken;
  final String? message;
  final dynamic data;

  static bool extractRequires2fa(dynamic data) {
    if (data is! Map) return false;
    for (final key in const <String>[
      'requires_2fa',
      'requires2fa',
      'two_factor_required',
      'totp_required',
      'mfa_required',
    ]) {
      if (data[key] == true) return true;
    }
    final nested = data['data'];
    if (nested is Map) {
      return extractRequires2fa(nested);
    }
    return false;
  }

  static String? extractTempToken(dynamic data) {
    if (data is! Map) return null;
    final tokens = data['tokens'];
    if (tokens is Map) {
      final fromTokens = extractTempToken(tokens);
      if (fromTokens != null) return fromTokens;
    }
    for (final key in const <String>[
      'access_token',
      'access',
      'temp_token',
      'challenge_token',
      'mfa_token',
      'two_factor_token',
      'partial_token',
      'token',
    ]) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    final nested = data['data'];
    if (nested is Map) {
      return extractTempToken(nested);
    }
    return null;
  }

  static String? extractRefreshToken(dynamic data) {
    if (data is! Map) return null;
    final tokens = data['tokens'];
    if (tokens is Map) {
      final fromTokens = extractRefreshToken(tokens);
      if (fromTokens != null) return fromTokens;
    }
    for (final key in const <String>['refresh_token', 'refresh']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    final nested = data['data'];
    if (nested is Map) {
      return extractRefreshToken(nested);
    }
    return null;
  }

  static int? extractAccessExpiresIn(dynamic data) {
    if (data is! Map) return null;
    final tokens = data['tokens'];
    if (tokens is Map) {
      final fromTokens = extractAccessExpiresIn(tokens);
      if (fromTokens != null) return fromTokens;
    }
    final value = data['access_expires_in'] ?? data['expires_in'];
    if (value is num && value > 0) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    final nested = data['data'];
    if (nested is Map) {
      return extractAccessExpiresIn(nested);
    }
    return null;
  }
}

class TwoFactorVerifyResult {
  const TwoFactorVerifyResult({
    required this.statusCode,
    this.message,
    this.data,
  });

  final int statusCode;
  final String? message;
  final dynamic data;
}

class AuthApiService {
  AuthApiService({ApiClient? client, TokenStorage? tokenStorage})
    : _tokenStorage = tokenStorage ?? TokenStorage.instance,
      _client = client ?? ApiClient(tokenStorage: tokenStorage);

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  Future<bool> refreshSession() => _client.tryRefreshToken();

  Future<void> _persistTokens(dynamic data) async {
    final accessToken = OtpVerifyResult.extractTempToken(data);
    if (accessToken == null || accessToken.isEmpty) return;
    final refreshToken = OtpVerifyResult.extractRefreshToken(data);
    final expiresIn = OtpVerifyResult.extractAccessExpiresIn(data);
    ApiClient.sessionToken = accessToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      ApiClient.refreshToken = refreshToken;
    }
    await _tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      accessExpiresInSeconds: expiresIn,
    );
  }

  Future<OtpVerifyResult> passwordLogin({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.passwordLogin,
      data: <String, String>{'email': email.trim(), 'password': password},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to sign in (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final requires2fa = OtpVerifyResult.extractRequires2fa(response.data);
    final token = OtpVerifyResult.extractTempToken(response.data);
    if (!requires2fa && token != null && token.isNotEmpty) {
      await _persistTokens(response.data);
    }

    return OtpVerifyResult(
      statusCode: statusCode,
      requires2fa: requires2fa,
      tempToken: token,
      message: ApiException.extractMessage(response.data),
      data: response.data,
    );
  }

  Future<OtpSendResult> sendOtp({required String email}) async {
    final response = await _client.post(
      ApiEndpoints.sendOtp,
      data: <String, String>{'email': email.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to send verification code (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    return OtpSendResult(
      statusCode: statusCode,
      message: ApiException.extractMessage(response.data),
      data: response.data,
    );
  }

  Future<OtpVerifyResult> verifyOtp({
    required String email,
    required String code,
  }) async {
    final response = await _client.post(
      ApiEndpoints.verifyOtp,
      data: <String, String>{'email': email.trim(), 'code': code.trim()},
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to verify code (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final requires2fa = OtpVerifyResult.extractRequires2fa(response.data);
    final token = OtpVerifyResult.extractTempToken(response.data);
    if (!requires2fa && token != null && token.isNotEmpty) {
      await _persistTokens(response.data);
    }

    return OtpVerifyResult(
      statusCode: statusCode,
      requires2fa: requires2fa,
      tempToken: token,
      message: ApiException.extractMessage(response.data),
      data: response.data,
    );
  }

  Future<TwoFactorVerifyResult> verify2fa({
    required String code,
    String? token,
  }) async {
    final trimmedToken = token?.trim();
    final response = await _client.post(
      ApiEndpoints.verify2fa,
      data: <String, String>{'code': code.trim()},
      options: trimmedToken != null && trimmedToken.isNotEmpty
          ? Options(
              headers: <String, String>{
                'Authorization': 'Bearer $trimmedToken',
              },
            )
          : null,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to verify authentication code (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    await _persistTokens(response.data);

    return TwoFactorVerifyResult(
      statusCode: statusCode,
      message: ApiException.extractMessage(response.data),
      data: response.data,
    );
  }
}
