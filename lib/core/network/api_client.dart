import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_endpoints.dart';
import '../services/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    String? baseUrl,
    Dio? dio,
    TokenStorage? tokenStorage,
    Duration timeout = const Duration(seconds: 15),
  }) : _explicitBaseUrl = baseUrl,
       _tokenStorage = tokenStorage ?? TokenStorage.instance,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl ?? '',
               connectTimeout: timeout,
               receiveTimeout: timeout,
               sendTimeout: timeout,
               headers: const <String, String>{
                 'Content-Type': 'application/json',
                 'Accept': 'application/json',
                 'X-Auth-Mode': 'token',
               },
             ),
           );

  static String? sessionToken;
  static String? refreshToken;
  static VoidCallback? onSessionExpired;
  static Future<bool>? _refreshInFlight;

  static const Set<String> _noRefreshPaths = <String>{
    ApiEndpoints.passwordLogin,
    ApiEndpoints.sendOtp,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.verify2fa,
    ApiEndpoints.refreshToken,
  };

  final String? _explicitBaseUrl;
  final TokenStorage _tokenStorage;
  final Dio _dio;

  void _ensureBaseUrl() {
    final resolvedBaseUrl = (_explicitBaseUrl ?? ApiEndpoints.baseUrl).trim();
    if (resolvedBaseUrl.isEmpty && _dio.options.baseUrl.trim().isEmpty) {
      throw const ApiException(message: 'BASE_URL is missing in .env.');
    }
    if (_dio.options.baseUrl.trim().isEmpty) {
      _dio.options.baseUrl = resolvedBaseUrl;
    }
  }

  Options _prepareRequest(Options? options) {
    _ensureBaseUrl();

    final mergedHeaders = <String, dynamic>{...?options?.headers};
    final token = sessionToken?.trim();
    final hasAuthHeader = mergedHeaders.keys.any(
      (k) => k.toLowerCase() == 'authorization',
    );
    if (!hasAuthHeader && token != null && token.isNotEmpty) {
      mergedHeaders['Authorization'] = 'Bearer $token';
    }

    return (options ?? Options()).copyWith(headers: mergedHeaders);
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _sendWithRetry(
      path: path,
      send: () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: _prepareRequest(options),
      ),
    );
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _sendWithRetry(
      path: path,
      send: () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _prepareRequest(options),
      ),
    );
  }

  Future<Response<dynamic>> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _sendWithRetry(
      path: path,
      send: () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _prepareRequest(options),
      ),
    );
  }

  Future<Response<dynamic>> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _sendWithRetry(
      path: path,
      send: () => _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _prepareRequest(options),
      ),
    );
  }

  Future<Response<dynamic>> _sendWithRetry({
    required String path,
    required Future<Response<dynamic>> Function() send,
  }) async {
    _ensureBaseUrl();
    try {
      return await send();
    } on DioException catch (error) {
      final canRefresh =
          error.response?.statusCode == 401 &&
          !_noRefreshPaths.contains(path) &&
          (refreshToken?.trim().isNotEmpty ?? false);
      if (canRefresh) {
        final refreshed = await tryRefreshToken();
        if (refreshed) {
          try {
            return await send();
          } on DioException catch (retryError) {
            throw ApiException.fromDio(retryError);
          }
        }
        if (sessionToken == null) {
          onSessionExpired?.call();
        }
      }
      throw ApiException.fromDio(error);
    }
  }

  Future<bool> tryRefreshToken() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;

    final future = _performRefresh();
    _refreshInFlight = future;
    future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
    return future;
  }

  Future<bool> _performRefresh() async {
    final currentRefresh = refreshToken?.trim();
    if (currentRefresh == null || currentRefresh.isEmpty) {
      return false;
    }

    try {
      _ensureBaseUrl();
      final response = await _dio.post<dynamic>(
        ApiEndpoints.refreshToken,
        data: <String, String>{'refresh_token': currentRefresh},
        options: Options(
          headers: const <String, String>{
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'X-Auth-Mode': 'token',
          },
        ),
      );

      final statusCode = response.statusCode ?? 0;
      if (statusCode < 200 || statusCode >= 300) {
        if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
          await _clearSession();
        }
        return false;
      }

      final newAccess = _extractToken(response.data, const <String>[
        'access_token',
        'access',
        'token',
      ]);
      if (newAccess == null || newAccess.isEmpty) {
        await _clearSession();
        return false;
      }

      final newRefresh =
          _extractToken(response.data, const <String>[
            'refresh_token',
            'refresh',
          ]) ??
          currentRefresh;
      final expiresIn = _extractExpiresIn(response.data);

      sessionToken = newAccess;
      refreshToken = newRefresh;
      await _tokenStorage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
        accessExpiresInSeconds: expiresIn,
      );
      return true;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 400 || statusCode == 401 || statusCode == 403) {
        await _clearSession();
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _clearSession() async {
    sessionToken = null;
    refreshToken = null;
    await _tokenStorage.clearTokens();
  }

  static String? _extractToken(dynamic data, List<String> keys) {
    if (data is! Map) return null;
    final tokens = data['tokens'];
    if (tokens is Map) {
      final fromTokens = _extractToken(tokens, keys);
      if (fromTokens != null) return fromTokens;
    }
    for (final key in keys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    final nested = data['data'];
    if (nested is Map) {
      return _extractToken(nested, keys);
    }
    return null;
  }

  static int? _extractExpiresIn(dynamic data) {
    if (data is! Map) return null;
    final tokens = data['tokens'];
    if (tokens is Map) {
      final fromTokens = _extractExpiresIn(tokens);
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
      return _extractExpiresIn(nested);
    }
    return null;
  }
}
