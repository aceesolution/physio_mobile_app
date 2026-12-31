import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/reports/data/reports_api_service.dart';
import 'package:physiotherapy/features/reports/data/reports_model.dart';
import 'package:physiotherapy/features/reports/widgets/reports_host.dart';

const Map<String, dynamic> _sampleCatalog = <String, dynamic>{
  'groups': <Map<String, dynamic>>[
    <String, dynamic>{
      'name': 'Patients',
      'reports': <Map<String, dynamic>>[
        <String, dynamic>{
          'key': 'new_patients',
          'title': 'New patients',
          'description': 'Everyone registered in the period.',
          'filters': <String>['branch', 'period'],
        },
      ],
    },
    <String, dynamic>{
      'name': 'Stock',
      'reports': <Map<String, dynamic>>[
        <String, dynamic>{
          'key': 'low_stock',
          'title': 'Low stock',
          'description': 'Items at or below their reorder level.',
          'filters': <String>['branch'],
        },
      ],
    },
  ],
  'branches': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'name': 'Main Branch',
    },
  ],
  'physios': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'c8473b84-fd34-4cb8-8ba0-6661786f2e46',
      'name': 'Dr. Anita Karki',
    },
  ],
  'periods': <Map<String, dynamic>>[
    <String, dynamic>{
      'key': 'today',
      'label': 'Today',
      'from': '2026-12-31',
      'to': '2026-12-31',
      'from_bs': '2083-09-16',
      'to_bs': '2083-09-16',
    },
    <String, dynamic>{
      'key': 'this_month',
      'label': 'Poush 2083 (this month)',
      'from': '2026-12-16',
      'to': '2026-12-31',
      'from_bs': '2083-09-01',
      'to_bs': '2083-09-16',
    },
  ],
};

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  String responseBody = '{}';
  List<int>? responseBytes;
  int statusCode = 200;
  String contentType = 'application/json';
  Map<String, List<String>> extraHeaders = const <String, List<String>>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    final headers = <String, List<String>>{
      Headers.contentTypeHeader: <String>[contentType],
      ...extraHeaders,
    };
    if (responseBytes != null) {
      return ResponseBody.fromBytes(
        Uint8List.fromList(responseBytes!),
        statusCode,
        headers: headers,
      );
    }
    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: headers,
    );
  }

  @override
  void close({bool force = false}) {}
}

const Map<String, dynamic> _sampleNewPatientsReport = <String, dynamic>{
  'key': 'new_patients',
  'title': 'New patients',
  'group': 'Patients',
  'description': 'Everyone registered in the period.',
  'columns': <Map<String, dynamic>>[
    <String, dynamic>{
      'key': 'date_bs',
      'label': 'Registered (BS)',
      'kind': 'text',
    },
    <String, dynamic>{'key': 'code', 'label': 'Patient ID', 'kind': 'text'},
    <String, dynamic>{'key': 'name', 'label': 'Name', 'kind': 'text'},
    <String, dynamic>{'key': 'gender', 'label': 'Gender', 'kind': 'text'},
    <String, dynamic>{'key': 'age', 'label': 'Age', 'kind': 'int'},
    <String, dynamic>{'key': 'phone', 'label': 'Phone', 'kind': 'text'},
    <String, dynamic>{'key': 'district', 'label': 'District', 'kind': 'text'},
    <String, dynamic>{'key': 'source', 'label': 'Came via', 'kind': 'text'},
    <String, dynamic>{'key': 'count', 'label': 'Count', 'kind': 'int'},
  ],
  'rows': <Map<String, dynamic>>[
    <String, dynamic>{
      'date_bs': '2083-09-10',
      'code': '83F-0001',
      'name': 'Ram Bahadur Shrestha',
      'gender': 'Male',
      'age': 45,
      'phone': '9841000101',
      'district': 'Kathmandu',
      'source': 'Self / walk-in',
      'count': 1,
    },
    <String, dynamic>{
      'date_bs': '2083-09-12',
      'code': '83F-0009',
      'name': 'Ramesh Uprety',
      'gender': 'Male',
      'age': 25,
      'phone': '9800000000',
      'district': 'Jhapa',
      'source': 'Website',
      'count': 1,
    },
  ],
  'totals': <String, dynamic>{'count': 2},
  'period': <String, dynamic>{
    'from': '2026-12-16',
    'to': '2026-12-31',
    'from_bs': '2083-09-01',
    'to_bs': '2083-09-16',
  },
  'branch': '',
  'physio': '',
};

class _FakeReportsApi extends ReportsApiService {
  String? lastReportKey;
  String? lastFrom;
  String? lastTo;

  @override
  Future<ReportsCatalogModel> fetchReportsCatalog() async {
    return ReportsCatalogModel.fromJson(_sampleCatalog);
  }

  @override
  Future<ReportResultModel> fetchReport({
    required String key,
    String? from,
    String? to,
    String? branch,
    String? physio,
  }) async {
    lastReportKey = key;
    lastFrom = from;
    lastTo = to;
    return ReportResultModel.fromJson(_sampleNewPatientsReport);
  }
}

void main() {
  test('fetchReportsCatalog sends GET /reports and parses all fields',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleCatalog);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReportsApiService(client: ApiClient(dio: dio));

    final catalog = await service.fetchReportsCatalog();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/reports');
    expect(catalog.groups.length, 2);
    expect(catalog.groups.first.name, 'Patients');
    expect(catalog.groups.first.reports.single.key, 'new_patients');
    expect(
      catalog.groups.first.reports.single.filters,
      <String>['branch', 'period'],
    );
    expect(catalog.branches.single.name, 'Main Branch');
    expect(catalog.physios.single.name, 'Dr. Anita Karki');
    expect(catalog.periods.last.bsRangeLabel, '2083-09-01 to 2083-09-16 BS');
  });

  test('fetchReport sends GET /reports/{key} with params and parses', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleNewPatientsReport);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReportsApiService(client: ApiClient(dio: dio));

    final result = await service.fetchReport(
      key: 'new_patients',
      from: '2026-12-16',
      to: '2026-12-31',
      branch: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/reports/new_patients');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'from': '2026-12-16',
      'to': '2026-12-31',
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
    });
    expect(result.columns.length, 9);
    expect(result.columns.last.isNumeric, isTrue);
    expect(result.rows.length, 2);
    expect(result.rows.first[2], 'Ram Bahadur Shrestha');
    expect(result.totals.single.label, 'Count');
    expect(result.totals.single.value, '2');
    expect(result.period.bsRangeLabel, '2083-09-01 to 2083-09-16 BS');
  });

  test('exportReport handles 202 preparing JSON response', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 202
      ..responseBody = jsonEncode(<String, dynamic>{'status': 'preparing'});
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReportsApiService(client: ApiClient(dio: dio));

    final result = await service.exportReport(
      key: 'new_patients',
      file: 'xlsx',
      from: '2026-12-16',
      to: '2026-12-31',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/reports/new_patients/export');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'file': 'xlsx',
      'from': '2026-12-16',
      'to': '2026-12-31',
    });
    expect(result.isPreparing, isTrue);
    expect(result.status, 'preparing');
    expect(result.bytes, isEmpty);
  });

  test('exportReport handles 200 binary file response', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 200
      ..contentType = 'application/pdf'
      ..extraHeaders = <String, List<String>>{
        'content-disposition': <String>[
          'attachment; filename="new_patients.pdf"',
        ],
      }
      ..responseBytes = <int>[37, 80, 68, 70];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReportsApiService(client: ApiClient(dio: dio));

    final result = await service.exportReport(
      key: 'new_patients',
      file: 'pdf',
    );

    expect(result.isPreparing, isFalse);
    expect(result.status, 'ready');
    expect(result.fileName, 'new_patients.pdf');
    expect(result.bytes, <int>[37, 80, 68, 70]);
  });

  testWidgets('ReportsHost renders catalog and opens report detail', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeReportsApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) =>
            ClampedTextScale(child: child ?? const SizedBox.shrink()),
        home: ReportsHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PATIENTS'), findsOneWidget);
    expect(find.text('New patients'), findsOneWidget);
    expect(find.text('STOCK'), findsOneWidget);

    await tester.tap(find.text('New patients'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastReportKey, 'new_patients');
    expect(fakeApi.lastFrom, '2026-12-16');
    expect(fakeApi.lastTo, '2026-12-31');
    expect(find.text('2083-09-01 to 2083-09-16 BS'), findsOneWidget);
    expect(find.text('Poush 2083 (this month)'), findsOneWidget);
    expect(find.text('Ram Bahadur Shrestha'), findsWidgets);
    expect(find.text('Branch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
