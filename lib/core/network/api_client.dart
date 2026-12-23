import 'package:dio/dio.dart';

import '../config/api_endpoints.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    String? baseUrl,
    Dio? dio,
    Duration timeout = const Duration(seconds: 15),
  }) : _explicitBaseUrl = baseUrl,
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
               },
             ),
           );

  static String? sessionToken;

  final String? _explicitBaseUrl;
  final Dio _dio;

  Options _prepareRequest(Options? options) {
    final resolvedBaseUrl = (_explicitBaseUrl ?? ApiEndpoints.baseUrl).trim();
    if (resolvedBaseUrl.isEmpty && _dio.options.baseUrl.trim().isEmpty) {
      throw const ApiException(message: 'BASE_URL is missing in .env.');
    }
    if (_dio.options.baseUrl.trim().isEmpty) {
      _dio.options.baseUrl = resolvedBaseUrl;
    }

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
  }) async {
    final requestOptions = _prepareRequest(options);
    try {
      return await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: requestOptions,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    final requestOptions = _prepareRequest(options);
    try {
      return await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: requestOptions,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
