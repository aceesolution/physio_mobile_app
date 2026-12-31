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
import 'package:physiotherapy/features/referrals/widgets/doctor_form_sheet.dart';
import 'package:physiotherapy/features/referrals/widgets/festival_greeting_sheet.dart';

const Map<String, dynamic> _sampleDoctorWithStats = <String, dynamic>{
  'id': 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
  'name': 'anita karki',
  'phone': '9876543210',
  'email': 'anita@gmail.com',
  'nmc_number': '123456',
  'specialty': 'shoulder',
  'qualification': '',
  'hospital': 'Amda',
  'status': 'active',
  'status_label': 'Portal access',
  'notify_email': true,
  'notify_sms': true,
  'notes': '',
  'has_login': false,
  'created_at': '2026-12-30T15:43:47.151154+05:45',
  'referrals': 5,
  'visited': 0,
  'revenue': '0.00',
  'last_referral': '2026-12-30T09:59:49.723056Z',
};

const Map<String, dynamic> _sampleDoctorCreated = <String, dynamic>{
  'id': 'f98983a3-9efb-4cea-bd6b-f2f5c9dc1afe',
  'name': 'ace',
  'phone': '9870000000',
  'email': 'ace@gmail.com',
  'nmc_number': '23456',
  'specialty': 'idk',
  'qualification': 'idk',
  'hospital': 'acce',
  'status': 'unlinked',
  'status_label': 'No login',
  'notify_email': true,
  'notify_sms': true,
  'notes': 'asf',
  'has_login': false,
  'created_at': '2026-12-30T16:05:56.174502+05:45',
};

const Map<String, dynamic> _samplePortalCreated = <String, dynamic>{
  'id': '0f41201c-2f84-40b2-a4b2-1c671b9cd2d3',
  'name': 'qwerty',
  'phone': '9876543210',
  'email': 'qwerty@gmail.com',
  'nmc_number': '098765',
  'specialty': 'qwerty',
  'qualification': '',
  'hospital': 'qwerty',
  'status': 'active',
  'status_label': 'Portal access',
  'notify_email': true,
  'notify_sms': true,
  'notes': '',
  'has_login': false,
  'created_at': '2026-12-30T16:08:04.741531+05:45',
  'kept_own_password': false,
};

const Map<String, dynamic> _sampleGreetingPreview = <String, dynamic>{
  'recipients': 2,
  'names': <String>['naruto', 'qwerty'],
  'preview':
      'Happy Dashain, Dr. naruto! Thank you for trusting us with your patients. - Demo Clinic',
  'last_sent': null,
  'sent': 0,
};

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

class _FakeDoctorsApi extends ReferralsApiService {
  bool? lastSendFlag;

  @override
  Future<DoctorGreetingResultModel> sendDoctorGreeting({
    required String festival,
    required bool send,
  }) async {
    lastSendFlag = send;
    return DoctorGreetingResultModel.fromJson(<String, dynamic>{
      ..._sampleGreetingPreview,
      'sent': send ? 2 : 0,
    });
  }
}

void main() {
  test('fetchDoctors parses list with stats', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<Map<String, dynamic>>[
        _sampleDoctorWithStats,
      ]);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final result = await service.fetchDoctors();
    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/doctors');
    expect(result.single.name, 'anita karki');
    expect(result.single.statusLabel, 'Portal access');
    expect(result.single.referrals, 5);
    expect(result.single.visited, 0);
    expect(result.single.revenue, 0);
  });

  test('createDoctor sends POST /doctors and parses response', () async {
    final adapter = _RecordingAdapter()
      ..responseStatus = 201
      ..responseBody = jsonEncode(_sampleDoctorCreated);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final created = await service.createDoctor(
      name: 'ace',
      phone: '9870000000',
      email: 'ace@gmail.com',
      nmcNumber: '23456',
      specialty: 'idk',
      qualification: 'idk',
      hospital: 'acce',
      notes: 'asf',
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/doctors');
    expect(created.status, 'unlinked');
    expect(created.statusLabel, 'No login');
  });

  test('createDoctorPortal sends POST /doctors/portal', () async {
    final adapter = _RecordingAdapter()
      ..responseStatus = 201
      ..responseBody = jsonEncode(_samplePortalCreated);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final portal = await service.createDoctorPortal(
      name: 'qwerty',
      email: 'qwerty@gmail.com',
      password: 'Password123',
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/doctors/portal');
    expect(portal.keptOwnPassword, isFalse);
    expect(portal.status, 'active');
  });

  test('updateDoctor and disableDoctor send PATCH & POST /disable', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        ..._sampleDoctorCreated,
        'name': 'naruto',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final updated = await service.updateDoctor(
      id: 'f98983a3-9efb-4cea-bd6b-f2f5c9dc1afe',
      name: 'naruto',
    );
    expect(adapter.lastOptions?.method, 'PATCH');
    expect(
      adapter.lastOptions?.path,
      '/doctors/f98983a3-9efb-4cea-bd6b-f2f5c9dc1afe',
    );
    expect(updated.name, 'naruto');

    adapter.responseBody = jsonEncode(<String, dynamic>{
      ..._sampleDoctorWithStats,
      'status': 'disabled',
      'status_label': 'Disabled',
    });
    final disabled = await service.disableDoctor(
      'dd509ff6-b2e9-4879-819e-ecec7c954e14',
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/doctors/dd509ff6-b2e9-4879-819e-ecec7c954e14/disable',
    );
    expect(disabled.isDisabled, isTrue);
  });

  test('sendDoctorGreeting sends POST /doctors/greeting', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleGreetingPreview);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final result = await service.sendDoctorGreeting(
      festival: 'Dashain',
      send: false,
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/doctors/greeting');
    expect(result.recipients, 2);
    expect(result.names, <String>['naruto', 'qwerty']);
    expect(result.sent, 0);
  });

  testWidgets('FestivalGreetingSheet previews and fits 320x568 @1.3x', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeDoctorsApi();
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
            child: FestivalGreetingSheet(apiService: fakeApi),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Dashain');
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastSendFlag, isFalse);
    expect(find.text('naruto, qwerty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('DoctorFormSheet edit mode fits 320x568 @1.3x', (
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
            child: DoctorFormSheet(
              apiService: _FakeDoctorsApi(),
              initialDoctor: ReferralDoctorModel.fromJson(
                _sampleDoctorWithStats,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Disable doctor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
