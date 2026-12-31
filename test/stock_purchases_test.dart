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
import 'package:physiotherapy/features/stock/widgets/stock_purchase_detail_sheet.dart';

const Map<String, dynamic> _samplePurchaseDetail = <String, dynamic>{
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
  'returned': '0.00',
  'paid': '100.00',
  'due': '5550.00',
  'notes': '',
  'created_at': '2026-12-31T10:44:34.052303+05:45',
  'items': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '62f93d49-f7d1-4707-b007-e44fe0436bd9',
      'item': '9f8312b0-58fb-4188-af21-dab403cd3e9e',
      'item_name': 'para',
      'unit': 'pcs',
      'qty': '50.00',
      'rate': '100.00',
      'tax_type': 'vat13',
      'amount': '5000.00',
      'vat': '650.00',
      'returned_qty': '0.00',
    },
  ],
  'returns': <dynamic>[],
  'payments': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'c807964a-5a2f-49b9-992a-4a283d76a31d',
      'amount': '100.00',
      'mode': 'cash',
      'reference': 'qwerty',
      'date_bs': '2083-09-15',
      'purchase': 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
      'purchase_number': 'PUR-8384-0002',
      'created_at': '2026-12-31T10:44:34.071540+05:45',
    },
  ],
};

const List<Map<String, dynamic>> _sampleSuppliers = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': '17877cda-948d-4531-89ba-5da785e4249c',
    'name': 'ram',
    'pan': '123456',
    'phone': '9876000000',
    'address': 'dmk 11',
    'active': true,
    'notes': 'ram test suppliers',
    'due': '0.00',
  },
];

const Map<String, dynamic> _samplePayResponse = <String, dynamic>{
  'id': 'f3aa8c4e-dad8-41d9-84e5-c9c27e47a46c',
  'amount': '5550.00',
  'mode': 'cash',
  'reference': 'check-123456',
  'date_bs': '2083-09-15',
  'purchase': 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
  'purchase_number': 'PUR-8384-0002',
  'created_at': '2026-12-31T10:46:55.374166+05:45',
};

const Map<String, dynamic> _sampleReturnResponse = <String, dynamic>{
  'id': '26d6013b-9742-4135-ac75-641d67f6dc31',
  'date': '2026-12-31',
  'date_bs': '2083-09-16',
  'amount': '339.00',
  'reason': 'expired',
  'lines': <Map<String, dynamic>>[
    <String, dynamic>{
      'purchase_item': '62f93d49-f7d1-4707-b007-e44fe0436bd9',
      'item': 'para',
      'qty': '3.00',
      'amount': '339.00',
    },
  ],
  'created_at': '2026-12-31T10:48:42.074591+05:45',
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

class _FakePurchaseApi extends StockApiService {
  @override
  Future<StockPurchaseDetailModel> fetchPurchaseDetail(String id) async {
    return StockPurchaseDetailModel.fromJson(_samplePurchaseDetail);
  }
}

void main() {
  test('fetchPurchases parses paginated list and query params', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        'count': 1,
        'next': null,
        'previous': null,
        'results': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'ea01b83d-8be3-4e42-9895-fcf28bd05223',
            'number': 'PUR-8384-0001',
            'supplier': '17877cda-948d-4531-89ba-5da785e4249c',
            'supplier_name': 'ram',
            'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
            'branch_name': 'Main Branch',
            'bill_no': '1234567890',
            'date': '2026-12-30',
            'date_bs': '2083-09-15',
            'subtotal': '100.00',
            'vat': '0.00',
            'total': '100.00',
            'returned': '0.00',
            'paid': '100.00',
            'due': '0.00',
            'notes': '',
            'created_at': '2026-12-31T09:57:47.646782+05:45',
          },
        ],
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final result = await service.fetchPurchases(dueOnly: true, q: 'ram');

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/stock/purchases');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'page': 1,
      'due': '1',
      'q': 'ram',
    });
    expect(result.count, 1);
    expect(result.results.single.number, 'PUR-8384-0001');
  });

  test('createPurchase sends lines and optional payment', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_samplePurchaseDetail);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final created = await service.createPurchase(
      supplierId: '17877cda-948d-4531-89ba-5da785e4249c',
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      date: '2026-12-30',
      billNo: '1234567890',
      lines: const <({String itemId, num qty, num rate, String? taxType})>[
        (
          itemId: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
          qty: 50,
          rate: 100,
          taxType: null,
        ),
      ],
      paymentAmount: 100,
      paymentMode: 'cash',
      paymentReference: 'qwerty',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/stock/purchases');
    expect(created.number, 'PUR-8384-0002');
    expect(created.vat, 650);
    expect(created.items.single.itemName, 'para');
    expect(created.payments.single.reference, 'qwerty');
  });

  test('fetchSuppliers parses active suppliers list', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleSuppliers);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final suppliers = await service.fetchSuppliers(active: true);

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/stock/suppliers');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'active': '1',
    });
    expect(suppliers.single.name, 'ram');
    expect(suppliers.single.pan, '123456');
  });

  test('paySupplier sends POST /stock/suppliers/{id}/pay', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_samplePayResponse);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final payment = await service.paySupplier(
      supplierId: '17877cda-948d-4531-89ba-5da785e4249c',
      amount: 5550,
      mode: 'cash',
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      date: '2026-12-30',
      reference: 'check-123456',
      purchaseId: 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/stock/suppliers/17877cda-948d-4531-89ba-5da785e4249c/pay',
    );
    expect(payment.amount, 5550);
    expect(payment.purchaseNumber, 'PUR-8384-0002');
  });

  test('returnPurchase sends POST /stock/purchases/{id}/return', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_sampleReturnResponse);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final ret = await service.returnPurchase(
      id: 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
      date: '2026-12-31',
      reason: 'expired',
      lines: const <({String purchaseItemId, num qty})>[
        (purchaseItemId: '62f93d49-f7d1-4707-b007-e44fe0436bd9', qty: 3),
      ],
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/stock/purchases/cec60ed4-c917-49dc-92e3-c41e9605e0bf/return',
    );
    expect(ret.amount, 339);
    expect(ret.reason, 'expired');
    expect(ret.lines.single.item, 'para');
  });

  testWidgets('StockPurchaseDetailSheet fits 320x568 @1.3x', (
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
            child: StockPurchaseDetailSheet(
              purchaseId: 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
              purchaseNumber: 'PUR-8384-0002',
              apiService: _FakePurchaseApi(),
              paymentModeOptions: const <AppDropdownOption<String>>[
                AppDropdownOption<String>(value: 'cash', label: 'Cash'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pay due'), findsOneWidget);
    expect(find.text('Return items'), findsOneWidget);
    expect(find.text('para'), findsOneWidget);
    expect(find.text('PAYMENTS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
