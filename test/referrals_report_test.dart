import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/referrals/data/referrals_api_service.dart';
import 'package:physiotherapy/features/referrals/pages/referrals_page.dart';

const Map<String, dynamic> _sampleReport = <String, dynamic>{
  'year': 2083,
  'month': 9,
  'month_name': 'Poush',
  'from': '2026-12-16',
  'to': '2027-01-14',
  'rows': <Map<String, dynamic>>[
    <String, dynamic>{
      'doctor': 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
      'name': 'anita karki',
      'hospital': 'Amda',
      'referred': 1,
      'came': 0,
      'discharged': 0,
      'dropped': 0,
      'waiting': 1,
      'revenue': '0.00',
    },
  ],
  'total': 1,
  'revenue_total': '0.00',
};

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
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
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('fetchReferralReport sends GET /referrals/report and parses', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleReport);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final report = await service.fetchReferralReport(month: 9, year: 2083);

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/referrals/report');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'month': 9,
      'year': 2083,
    });
    expect(report.year, 2083);
    expect(report.month, 9);
    expect(report.monthName, 'Poush');
    expect(report.total, 1);
    expect(report.revenueTotal, 0);
    expect(report.rows.single.name, 'anita karki');
    expect(report.rows.single.hospital, 'Amda');
    expect(report.rows.single.referred, 1);
    expect(report.rows.single.waiting, 1);
  });

  testWidgets('Top referrers populated card fits 320x568 @1.3x', (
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
        home: ReferralsPage(
          initialTab: ReferralsTab.topReferrers,
          monthOptions: const <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: '9', label: 'Poush'),
          ],
          selectedMonthId: '9',
          yearOptions: const <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: '2083', label: '2083'),
          ],
          selectedYearId: '2083',
          topReferrers: const <TopReferrerItem>[
            TopReferrerItem(
              id: 'dd509ff6-b2e9-4879-819e-ecec7c954e14',
              doctorName: 'anita karki',
              hospital: 'Amda',
              referralsCount: 1,
              cameCount: 0,
              waitingCount: 1,
              dischargedCount: 0,
              droppedCount: 0,
              collectedAmount: 0,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('anita karki'), findsOneWidget);
    expect(find.text('Waiting: 1'), findsOneWidget);
    expect(find.text('Discharged: 0'), findsOneWidget);
    expect(find.text('Dropped: 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
