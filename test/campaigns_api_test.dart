import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/campaigns/data/campaigns_api_service.dart';
import 'package:physiotherapy/features/campaigns/data/campaigns_model.dart';
import 'package:physiotherapy/features/campaigns/widgets/campaign_preview_sheet.dart';
import 'package:physiotherapy/features/campaigns/widgets/campaigns_host.dart';

const List<Map<String, dynamic>> _sampleCampaigns = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': '5aece62a-a036-4838-b88d-f7c97b794b12',
    'title': 'Holi greetings',
    'subject': 'Happy Holi from {clinic}',
    'body':
        'Dear {name},\n\nHappy Holi! Enjoy the colours, and take care on slippery floors.\n\n{clinic}',
    'audience': 'all',
    'months': 6,
    'status': 'draft',
    'sent_at': null,
    'sent_by_name': '',
    'recipients': 0,
    'created_at': '2026-12-31T11:53:30.481225+05:45',
  },
];

const List<Map<String, dynamic>> _samplePresets = <Map<String, dynamic>>[
  <String, dynamic>{
    'key': 'dashain',
    'title': 'Dashain greetings',
    'subject': 'Happy Dashain from {clinic}',
    'body': 'Dear {name},\n\nVijaya Dashami ko shubhakamana!\n\n{clinic}',
  },
];

const Map<String, dynamic> _samplePreview = <String, dynamic>{
  'recipients': 0,
  'subject': 'Happy Tihar from {clinic}',
  'body':
      'Dear {name},\n\nShubha Deepawali! Wishing you and your family a bright Tihar.\n\n{clinic}',
};

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  String responseBody = '{}';
  int statusCode = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeCampaignsApi extends CampaignsApiService {
  @override
  Future<List<CampaignModel>> fetchCampaigns() async {
    return _sampleCampaigns
        .map(CampaignModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<CampaignPresetModel>> fetchPresets() async {
    return _samplePresets
        .map(CampaignPresetModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<CampaignPreviewModel> fetchPreview(String id) async {
    return CampaignPreviewModel.fromJson(_samplePreview);
  }
}

void main() {
  test('fetchCampaigns parses GET /campaigns list', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleCampaigns);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = CampaignsApiService(client: ApiClient(dio: dio));

    final result = await service.fetchCampaigns();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/campaigns');
    expect(result.single.title, 'Holi greetings');
    expect(result.single.isDraft, isTrue);
    expect(result.single.statusLabel, 'Draft');
  });

  test('fetchPresets parses GET /campaigns/presets list', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_samplePresets);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = CampaignsApiService(client: ApiClient(dio: dio));

    final presets = await service.fetchPresets();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/campaigns/presets');
    expect(presets.single.key, 'dashain');
    expect(presets.single.title, 'Dashain greetings');
  });

  test('createCampaign sends POST /campaigns and parses response', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(<String, dynamic>{
        'id': 'fc276fdc-9312-4778-bb4f-78dbe46b7d13',
        'title': 'Dashain greetings',
        'subject': 'Happy Tihar from {clinic}',
        'body': 'Dear {name},',
        'audience': 'all',
        'months': 6,
        'status': 'draft',
        'sent_at': null,
        'sent_by_name': '',
        'recipients': 0,
        'created_at': '2026-12-31T12:01:54.193094+05:45',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = CampaignsApiService(client: ApiClient(dio: dio));

    final created = await service.createCampaign(
      title: 'Dashain greetings',
      subject: 'Happy Tihar from {clinic}',
      body: 'Dear {name},',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/campaigns');
    expect(created.id, 'fc276fdc-9312-4778-bb4f-78dbe46b7d13');
    expect(created.audience, 'all');
  });

  test('fetchPreview parses GET /campaigns/{id}/preview', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_samplePreview);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = CampaignsApiService(client: ApiClient(dio: dio));

    final preview = await service.fetchPreview(
      'fc276fdc-9312-4778-bb4f-78dbe46b7d13',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(
      adapter.lastOptions?.path,
      '/campaigns/fc276fdc-9312-4778-bb4f-78dbe46b7d13/preview',
    );
    expect(preview.recipients, 0);
    expect(preview.subject, 'Happy Tihar from {clinic}');
  });

  test('deleteCampaign sends DELETE /campaigns/{id}', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 204
      ..responseBody = '';
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = CampaignsApiService(client: ApiClient(dio: dio));

    await service.deleteCampaign('fc276fdc-9312-4778-bb4f-78dbe46b7d13');

    expect(adapter.lastOptions?.method, 'DELETE');
    expect(
      adapter.lastOptions?.path,
      '/campaigns/fc276fdc-9312-4778-bb4f-78dbe46b7d13',
    );
  });

  testWidgets('CampaignPreviewSheet renders cleanly at 320x568 @1.3x', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: ClampedTextScale(child: child ?? const SizedBox.shrink()),
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: CampaignPreviewSheet(
              campaign: CampaignModel.fromJson(_sampleCampaigns.first),
              apiService: _FakeCampaignsApi(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DRAFT'), findsOneWidget);
    expect(find.text('EMAIL SUBJECT'), findsOneWidget);
    expect(find.text('Delete draft'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CampaignsHost loads list from API', (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: CampaignsHost(apiService: _FakeCampaignsApi()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Holi greetings'), findsOneWidget);
    expect(find.text('Happy Holi from {clinic}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
