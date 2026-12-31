import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'campaigns_model.dart';

class CampaignsApiService {
  CampaignsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<CampaignModel>> fetchCampaigns() async {
    final response = await _client.get(ApiEndpoints.campaigns);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load campaigns (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => CampaignModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /campaigns.',
    );
  }

  Future<List<CampaignPresetModel>> fetchPresets() async {
    final response = await _client.get(ApiEndpoints.campaignPresets);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load campaign presets (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => CampaignPresetModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false);
    }

    throw const ApiException(
      message: 'Unexpected response format from /campaigns/presets.',
    );
  }

  Future<CampaignModel> createCampaign({
    required String title,
    required String subject,
    required String body,
    String audience = 'all',
    int months = 6,
  }) async {
    final payload = <String, dynamic>{
      'title': title.trim(),
      'subject': subject.trim(),
      'body': body,
      'audience': audience.trim(),
      'months': months,
    };

    final response = await _client.post(ApiEndpoints.campaigns, data: payload);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create campaign (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return CampaignModel.fromJson(raw);
    }
    if (raw is Map) {
      return CampaignModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from POST /campaigns.',
    );
  }

  Future<CampaignPreviewModel> fetchPreview(String id) async {
    final endpoint = ApiEndpoints.campaignPreview(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load campaign preview (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return CampaignPreviewModel.fromJson(raw);
    }
    if (raw is Map) {
      return CampaignPreviewModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<void> deleteCampaign(String id) async {
    final endpoint = ApiEndpoints.campaignDetail(id);
    final response = await _client.delete(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to delete campaign (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }
}
