import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.rawData});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    final serverMessage = extractMessage(data);
    if (serverMessage != null && serverMessage.isNotEmpty) {
      return ApiException(
        message: serverMessage,
        statusCode: statusCode,
        rawData: data,
      );
    }

    final fallback = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'Request timed out. Please try again.',
      DioExceptionType.connectionError =>
        'Unable to reach the server. Check your internet connection.',
      DioExceptionType.badCertificate =>
        'Secure connection failed. Please try again.',
      DioExceptionType.cancel => 'Request was cancelled.',
      _ =>
        statusCode != null
            ? 'Request failed (HTTP $statusCode).'
            : 'Something went wrong. Please try again.',
    };

    return ApiException(
      message: fallback,
      statusCode: statusCode,
      rawData: data,
    );
  }

  final String message;
  final int? statusCode;
  final dynamic rawData;

  static String? extractMessage(dynamic data) {
    if (data is String) {
      final trimmed = data.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    if (data is Map) {
      final errorObj = data['error'];
      if (errorObj is Map) {
        final fromFields = _extractFirstFieldError(errorObj['fields']);
        if (fromFields != null) return fromFields;
        final nestedMsg = errorObj['message'];
        if (nestedMsg is String && nestedMsg.trim().isNotEmpty) {
          return nestedMsg.trim();
        }
      }
      for (final key in const <String>['message', 'detail', 'error']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
      return _extractFirstFieldError(data['errors']) ??
          _extractFirstFieldError(data['fields']);
    }
    return null;
  }

  static String? _extractFirstFieldError(dynamic fields) {
    if (fields is! Map || fields.isEmpty) return null;
    final entry = fields.entries.first;
    final value = entry.value;
    String? message;
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is String && first.trim().isNotEmpty) {
        message = first.trim();
      }
    } else if (value is String && value.trim().isNotEmpty) {
      message = value.trim();
    }
    if (message == null) return null;
    return '${entry.key}: $message';
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
