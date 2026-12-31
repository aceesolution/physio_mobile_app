import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/stock/data/stock_api_service.dart';
import 'package:physiotherapy/features/stock/data/stock_model.dart';
import 'package:physiotherapy/features/stock/pages/stock_page.dart';
import 'package:physiotherapy/features/stock/widgets/stock_supplier_detail_sheet.dart';

const Map<String, dynamic> _sampleSupplierCreated = <String, dynamic>{
  'id': 'aaa23b9e-1101-4c57-9093-93fc0ce4459f',
  'name': 'sita',
  'pan': 'sita-123456',
  'phone': '9812340000',
  'address': 'damak',
  'active': true,
  'notes': 'sita test suppliers',
};

const Map<String, dynamic> _sampleSupplierDetail = <String, dynamic>{
  'id': '17877cda-948d-4531-89ba-5da785e4249c',
  'name': 'ram',
  'pan': '123456',
  'phone': '9876000000',
  'address': 'dmk 11',
  'active': true,
  'notes': 'ram test suppliers',
  'due': '-339.00',
  'purchases': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
      'number': 'PUR-8384-0002',
      'supplier': '17877cda-948d-4531-89ba-5da785e4249c',
      'supplier_name': 'ram',
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'branch_name': 'Main Branch',
      'bill_no': '1234567890',
      'date': '2026-12-30',
      'date_bs': '2083-09-15',
      'subtotal': '5000.00',
      'vat': '650.00',
      'total': '5650.00',
      'returned': '339.00',
      'paid': '5650.00',
      'due': '0.00',
      'notes': '',
      'created_at': '2026-12-31T10:44:34.052303+05:45',
    },
  ],
  'payments': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'f3aa8c4e-dad8-41d9-84e5-c9c27e47a46c',
      'amount': '5550.00',
      'mode': 'cash',
      'reference': 'check-123456',
      'date_bs': '2083-09-15',
      'purchase': 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
      'purchase_number': 'PUR-8384-0002',
      'created_at': '2026-12-31T10:46:55.374166+05:45',
    },
  ],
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

class _FakeSupplierApi extends StockApiService {
  @override
  Future<StockSupplierDetailModel> fetchSupplierDetail(String id) async {
    return StockSupplierDetailModel.fromJson(_sampleSupplierDetail);
  }
}

void main() {
  test('createSupplier sends POST /stock/suppliers and parses', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_sampleSupplierCreated);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final created = await service.createSupplier(
      name: 'sita',
      pan: 'sita-123456',
      phone: '9812340000',
      address: 'damak',
      notes: 'sita test suppliers',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/stock/suppliers');
    expect(created.name, 'sita');
    expect(created.due, 0);
  });

  test('fetchSupplierDetail parses negative due, purchases, payments',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleSupplierDetail);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final detail = await service.fetchSupplierDetail(
      '17877cda-948d-4531-89ba-5da785e4249c',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(
      adapter.lastOptions?.path,
      '/stock/suppliers/17877cda-948d-4531-89ba-5da785e4249c',
    );
    expect(detail.due, -339);
    expect(detail.purchases.single.number, 'PUR-8384-0002');
    expect(detail.payments.single.amount, 5550);
  });

  test('updateSupplier sends PATCH /stock/suppliers/{id}', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        'id': '17877cda-948d-4531-89ba-5da785e4249c',
        'name': 'ram',
        'pan': '123456',
        'phone': '9876000000',
        'address': 'damak 11',
        'active': true,
        'notes': 'ram test suppliers',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final updated = await service.updateSupplier(
      id: '17877cda-948d-4531-89ba-5da785e4249c',
      address: 'damak 11',
    );

    expect(adapter.lastOptions?.method, 'PATCH');
    expect(updated.address, 'damak 11');
  });

  test('voidSupplierPayment sends POST with reason', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 204
      ..responseBody = '';
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    await service.voidSupplierPayment(
      paymentId: 'f3aa8c4e-dad8-41d9-84e5-c9c27e47a46c',
      reason: 'entered twice',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/stock/supplier-payments/f3aa8c4e-dad8-41d9-84e5-c9c27e47a46c/void',
    );
    expect(adapter.lastOptions?.data, <String, dynamic>{
      'reason': 'entered twice',
    });
  });

  test('paySupplier parses response with null purchase', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(<String, dynamic>{
        'id': '67e0aa9a-cd7a-4576-a83d-a1b5d185804c',
        'amount': '5211.00',
        'mode': 'cash',
        'reference': 'check-123456',
        'date_bs': '2082-09-15',
        'purchase': null,
        'purchase_number': '',
        'created_at': '2026-12-31T11:00:35.474109+05:45',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final payment = await service.paySupplier(
      supplierId: '17877cda-948d-4531-89ba-5da785e4249c',
      amount: 5211,
      mode: 'cash',
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      date: '2025-12-30',
      reference: 'check-123456',
    );

    expect(payment.purchase, isEmpty);
    expect(payment.purchaseNumber, isEmpty);
    expect(payment.amount, 5211);
  });

  testWidgets(
      'StockSupplierDetailSheet & credit badge render at 320x568 @1.3x', (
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
            child: StockSupplierDetailSheet(
              supplierId: '17877cda-948d-4531-89ba-5da785e4249c',
              supplierName: 'ram',
              apiService: _FakeSupplierApi(),
              paymentModeOptions: const <AppDropdownOption<String>>[
                AppDropdownOption<String>(value: 'cash', label: 'Cash'),
              ],
              branches: const <StockBranchModel>[
                StockBranchModel(
                  id: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
                  name: 'Main Branch',
                  isMain: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CREDIT RS. 339.00'), findsOneWidget);
    expect(find.text('Edit supplier'), findsOneWidget);
    expect(find.text('Pay supplier'), findsOneWidget);
    expect(find.text('PURCHASES'), findsOneWidget);
    expect(find.text('PAYMENTS'), findsOneWidget);
    expect(find.text('Void'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Suppliers tab displays Credit for negative due', (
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
        home: const StockPage(
          initialTab: StockTab.suppliers,
          suppliers: <StockSupplierViewModel>[
            StockSupplierViewModel(
              id: 'sup-1',
              name: 'ram',
              phone: '9876000000',
              pan: '123456',
              address: 'dmk 11',
              dueAmount: -339,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NET CREDIT'), findsOneWidget);
    final listScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Credit '),
      200,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Credit '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
