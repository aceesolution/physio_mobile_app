import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/referrals/data/referrals_api_service.dart';
import 'package:physiotherapy/features/referrals/data/referrals_model.dart';
import 'package:physiotherapy/features/referrals/widgets/referrals_host.dart';

const Map<String, dynamic> _sampleReferral = <String, dynamic>{
  'id': '1c5e692c-b797-4bee-9189-f015b5a3b891',
  'code': 'REF-00001',
  'doctor': 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
  'doctor_name': 'anita karki',
  'source': 'clinic',
  'patient': null,
  'patient_label': '',
  'patient_name': 'ramesh',
  'phone': '9800000000',
  'age': 26,
  'gender': 'male',
  'diagnosis': 'shoulder pain',
  'notes': 'blah',
  'precautions': 'adasas',
  'urgency': 'routine',
  'urgency_label': 'Routine',
  'preferred_branch': null,
  'preferred_branch_name': '',
  'preferred_physio': null,
  'preferred_physio_name': '',
  'status': 'sent',
  'status_label': 'Referred',
  'status_changed_at': '2026-12-30T15:44:49.722157+05:45',
  'qr_token': 'lsP0rqHXV5sfG0fI',
  'attachments': <dynamic>[],
  'date_bs': '2083-09-15',
  'unread_messages': 0,
  'created_at': '2026-12-30T15:44:49.723056+05:45',
};

const List<Map<String, dynamic>> _sampleDoctorChoices = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
    'name': 'anita karki',
    'specialty': 'shoulder',
    'hospital': 'Amda',
    'nmc_number': '123456',
    'status': 'active',
  },
];

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  int responseStatus = 200;
  String responseBody = '{}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      responseBody,
      responseStatus,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeReferralsApi extends ReferralsApiService {
  String? lastStatusFilter;
  String? updatedStatus;

  @override
  Future<ReferralsResponseModel> fetchReferrals({
    String? status,
    String? q,
    String? messages,
    String? doctor,
    String? patient,
    int page = 1,
  }) async {
    lastStatusFilter = status;
    return ReferralsResponseModel(
      count: 1,
      results: <ReferralModel>[ReferralModel.fromJson(_sampleReferral)],
    );
  }

  @override
  Future<ReferralDetailModel> fetchReferralDetail(String id) async {
    return ReferralDetailModel.fromJson(<String, dynamic>{
      ..._sampleReferral,
      'updates': <dynamic>[],
      'shared': false,
    });
  }

  @override
  Future<ReferralModel> updateReferralStatus({
    required String id,
    required String status,
  }) async {
    updatedStatus = status;
    return ReferralModel.fromJson(<String, dynamic>{
      ..._sampleReferral,
      'patient': '6d2e8342-e94e-4147-9bad-7527de92e460',
      'patient_label': 'Ramesh Uprety (83F-0009)',
      'status': status,
      'status_label': status == 'booked' ? 'Booked' : 'Referred',
    });
  }

  @override
  Future<List<DoctorChoiceModel>> fetchDoctorChoices({
    String? q,
    String? status,
  }) async {
    return _sampleDoctorChoices
        .map(DoctorChoiceModel.fromJson)
        .toList(growable: false);
  }
}

void main() {
  test('fetchReferrals sends GET /referrals with status & parses', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        'count': 1,
        'next': null,
        'previous': null,
        'results': <Map<String, dynamic>>[_sampleReferral],
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final result = await service.fetchReferrals(status: 'sent');

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/referrals');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'page': 1,
      'status': 'sent',
    });
    expect(result.count, 1);
    expect(result.results.single.code, 'REF-00001');
    expect(result.results.single.doctorName, 'anita karki');
    expect(result.results.single.status, 'sent');
    expect(result.results.single.statusLabel, 'Referred');
  });

  test('createReferral sends POST /referrals and parses response', () async {
    final adapter = _RecordingAdapter()
      ..responseStatus = 201
      ..responseBody = jsonEncode(_sampleReferral);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final created = await service.createReferral(
      doctorId: 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
      patientName: 'ramesh',
      phone: '9800000000',
      age: 26,
      gender: 'male',
      diagnosis: 'shoulder pain',
      precautions: 'adasas',
      notes: 'blah',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/referrals');
    expect(created.id, '1c5e692c-b797-4bee-9189-f015b5a3b891');
    expect(created.qrToken, 'lsP0rqHXV5sfG0fI');
  });

  test('fetchReferralDetail parses updates and shared flag', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        ..._sampleReferral,
        'updates': <dynamic>[],
        'shared': false,
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final detail = await service.fetchReferralDetail(
      '1c5e692c-b797-4bee-9189-f015b5a3b891',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(
      adapter.lastOptions?.path,
      '/referrals/1c5e692c-b797-4bee-9189-f015b5a3b891',
    );
    expect(detail.shared, isFalse);
    expect(detail.updates, isEmpty);
  });

  test('updateReferralStatus sends POST /referrals/{id}/status', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        ..._sampleReferral,
        'patient': '6d2e8342-e94e-4147-9bad-7527de92e460',
        'patient_label': 'Ramesh Uprety (83F-0009)',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final updated = await service.updateReferralStatus(
      id: '1c5e692c-b797-4bee-9189-f015b5a3b891',
      status: 'sent',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/referrals/1c5e692c-b797-4bee-9189-f015b5a3b891/status',
    );
    expect(adapter.lastOptions?.data, <String, dynamic>{'status': 'sent'});
    expect(updated.patientLabel, 'Ramesh Uprety (83F-0009)');
  });

  test('fetchDoctorChoices parses list response', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleDoctorChoices);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final choices = await service.fetchDoctorChoices(q: 'anita');

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/doctors/choices');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'q': 'anita',
    });
    expect(choices.single.name, 'anita karki');
    expect(choices.single.hospital, 'Amda');
    expect(choices.single.nmcNumber, '123456');
  });

  testWidgets('ReferralsHost renders cards, opens detail, updates status', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeReferralsApi();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: ReferralsHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeApi.lastStatusFilter, 'sent');
    expect(find.text('ramesh'), findsOneWidget);
    expect(find.text('shoulder pain'), findsOneWidget);
    expect(find.text('Ref: anita karki'), findsOneWidget);

    // Open detail sheet
    await tester.tap(find.text('ramesh'));
    await tester.pumpAndSettle();

    expect(find.text('REF-00001'), findsOneWidget);
    expect(find.text('lsP0rqHXV5sfG0fI'), findsOneWidget);
    expect(find.text('UPDATE STATUS'), findsOneWidget);

    // Tap Booked status button
    await tester.ensureVisible(find.widgetWithText(AppButton, 'Booked'));
    await tester.tap(find.widgetWithText(AppButton, 'Booked'));
    await tester.pumpAndSettle();

    expect(fakeApi.updatedStatus, 'booked');
    expect(find.text('Ramesh Uprety (83F-0009)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ReferralsHost populated list fits 320x568 @1.3x', (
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
        home: ReferralsHost(apiService: _FakeReferralsApi()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
