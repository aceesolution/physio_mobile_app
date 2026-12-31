import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'reports_model.dart';

class ReportsApiService {
  ReportsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<ReportsCatalogModel> fetchReportsCatalog() async {
    final response = await _client.get(ApiEndpoints.reports);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load reports (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReportsCatalogModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReportsCatalogModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /reports.',
    );
  }

  Future<ReportResultModel> fetchReport({
    required String key,
    String? from,
    String? to,
    String? branch,
    String? physio,
  }) async {
    final endpoint = ApiEndpoints.reportDetail(key);
    final trimmedFrom = from?.trim() ?? '';
    final trimmedTo = to?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';

    final query = <String, dynamic>{
      if (trimmedFrom.isNotEmpty) 'from': trimmedFrom,
      if (trimmedTo.isNotEmpty) 'to': trimmedTo,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
    };

    final response = await _client.get(
      endpoint,
      queryParameters: query.isEmpty ? null : query,
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load report (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ReportResultModel.fromJson(raw);
    }
    if (raw is Map) {
      return ReportResultModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ReportExportResultModel> exportReport({
    required String key,
    required String file,
    String? from,
    String? to,
    String? branch,
    String? physio,
  }) async {
    final endpoint = ApiEndpoints.reportExport(key);
    final trimmedFrom = from?.trim() ?? '';
    final trimmedTo = to?.trim() ?? '';
    final trimmedBranch = branch?.trim() ?? '';
    final trimmedPhysio = physio?.trim() ?? '';

    final query = <String, dynamic>{
      'file': file.trim(),
      if (trimmedFrom.isNotEmpty) 'from': trimmedFrom,
      if (trimmedTo.isNotEmpty) 'to': trimmedTo,
      if (trimmedBranch.isNotEmpty) 'branch': trimmedBranch,
      if (trimmedPhysio.isNotEmpty) 'physio': trimmedPhysio,
    };

    final response = await _client.get(
      endpoint,
      queryParameters: query,
      options: Options(
        responseType: ResponseType.bytes,
        headers: const <String, String>{'Accept': '*/*'},
      ),
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      String? message;
      final rawErr = response.data;
      if (rawErr is List<int>) {
        try {
          message = ApiException.extractMessage(
            jsonDecode(utf8.decode(rawErr)),
          );
        } catch (_) {
          // Ignore non-JSON error bodies.
        }
      } else {
        message = ApiException.extractMessage(rawErr);
      }
      throw ApiException(
        message: message ?? 'Failed to export report (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final contentType =
        response.headers.value(Headers.contentTypeHeader) ?? '';
    final raw = response.data;

    if (statusCode == 202 || contentType.toLowerCase().contains('json')) {
      Map<String, dynamic> decoded = const <String, dynamic>{};
      if (raw is List<int>) {
        try {
          final parsed = jsonDecode(utf8.decode(raw));
          if (parsed is Map<String, dynamic>) {
            decoded = parsed;
          } else if (parsed is Map) {
            decoded = Map<String, dynamic>.from(parsed);
          }
        } catch (_) {
          // Treat unreadable 202 body as preparing.
        }
      } else if (raw is Map<String, dynamic>) {
        decoded = raw;
      } else if (raw is Map) {
        decoded = Map<String, dynamic>.from(raw);
      }
      return ReportExportResultModel.fromPreparingJson(decoded);
    }

    final disposition = response.headers.value('content-disposition') ?? '';
    final nameMatch = RegExp(
      r'filename="?([^";]+)"?',
      caseSensitive: false,
    ).firstMatch(disposition);
    final fileName = nameMatch?.group(1)?.trim().isNotEmpty == true
        ? nameMatch!.group(1)!.trim()
        : '${key.trim()}.${file.trim()}';

    return ReportExportResultModel(
      isPreparing: false,
      status: 'ready',
      fileName: fileName,
      contentType: contentType,
      bytes: raw is List<int> ? raw : const <int>[],
    );
  }
}
