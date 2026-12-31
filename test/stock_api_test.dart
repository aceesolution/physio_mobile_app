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
import 'package:physiotherapy/features/stock/widgets/stock_item_detail_sheet.dart';

const Map<String, dynamic> _sampleStock = <String, dynamic>{
  'rows': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'c91a41a2-0444-4b87-aba8-634a7748df10',
      'name': 'asdf',
      'sku': '',
      'unit': 'pcs',
      'category': 'Medicines',
      'qty': '1.00',
      'reorder_level': '10.00',
      'low': true,
      'cost_price': '100.00',
      'sale_price': '1200.00',
      'value': '100.00',
    },
  ],
  'value': '100.00',
  'low': 1,
  'branches': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'name': 'Main Branch',
      'is_main': true,
    },
  ],
};

const List<Map<String, dynamic>> _sampleCategories = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': 'ed748e35-480d-4356-bf15-d77919810931',
    'name': 'Supports & braces',
    'active': true,
    'sort': 0,
  },
  <String, dynamic>{
    'id': 'a3aef76a-cf8d-4235-8893-a5dfbd534c27',
    'name': 'Medicines',
    'active': true,
    'sort': 3,
  },
];

const Map<String, dynamic> _sampleItem = <String, dynamic>{
  'id': '9f8312b0-58fb-4188-af21-dab403cd3e9e',
  'name': 'para',
  'sku': 'para-123456',
  'category': 'a3aef76a-cf8d-4235-8893-a5dfbd534c27',
  'category_name': 'Medicines',
  'unit': 'pcs',
  'sale_price': '100.00',
  'cost_price': '0.00',
  'tax_type': 'zero',
  'reorder_level': '2.00',
  'for_sale': true,
  'use_in_treatment': false,
  'active': true,
  'notes': 'test message for para',
};

const Map<String, dynamic> _sampleOpening = <String, dynamic>{
  'id': 'd0b7e440-c181-488f-b0bd-076494b7e707',
  'kind': 'opening',
  'kind_label': 'Opening stock',
  'qty': '12.00',
  'balance': '12.00',
  'unit_cost': '100.00',
  'date': '2026-12-31',
  'date_bs': '2083-09-16',
  'branch_name': 'Main Branch',
  'reason': '',
  'reason_label': '',
  'note': '',
  'reference': '',
  'by': 'You',
  'created_at': '2026-12-31T10:28:03.795288+05:45',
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

const Map<String, dynamic> _sampleAdjust = <String, dynamic>{
  'id': '01471410-13ee-403a-8c95-99af6c57c3d4',
  'kind': 'adjust',
  'kind_label': 'Adjustment',
  'qty': '38.00',
  'balance': '50.00',
  'unit_cost': '100.00',
  'date': '2026-12-31',
  'date_bs': '2083-09-16',
  'branch_name': 'Main Branch',
  'reason': 'count',
  'reason_label': 'Stock count correction',
  'note': 'asdf',
  'reference': '',
  'by': 'You',
  'created_at': '2026-12-31T10:34:03.698179+05:45',
};

class _FakeStockApi extends StockApiService {
  @override
  Future<StockItemDetailModel> fetchItemDetail(String id) async {
    return StockItemDetailModel.fromJson(<String, dynamic>{
      ..._sampleItem,
      'levels': <dynamic>[],
      'qty': '0.00',
    });
  }

  @override
  Future<List<StockMovementModel>> fetchItemMovements({
    required String id,
    String? branchId,
  }) async {
    return <StockMovementModel>[
      StockMovementModel.fromJson(_sampleAdjust),
      StockMovementModel.fromJson(_sampleOpening),
    ];
  }
}

void main() {
  test('fetchStock sends GET /stock with query params and parses', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleStock);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final result = await service.fetchStock(lowOnly: true, q: 'asdf');

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/stock');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'low': '1',
      'q': 'asdf',
    });
    expect(result.low, 1);
    expect(result.value, 100);
    expect(result.rows.single.name, 'asdf');
    expect(result.rows.single.low, isTrue);
    expect(result.branches.single.isMain, isTrue);
  });

  test('fetchCategories parses GET /stock/categories list', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleCategories);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final categories = await service.fetchCategories();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/stock/categories');
    expect(categories.length, 2);
    expect(categories.first.name, 'Supports & braces');
  });

  test('createItem sends POST /stock/items and parses response', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_sampleItem);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final created = await service.createItem(
      name: 'para',
      sku: 'para-123456',
      categoryId: 'a3aef76a-cf8d-4235-8893-a5dfbd534c27',
      unit: 'pcs',
      salePrice: 100,
      taxType: 'zero',
      reorderLevel: 2,
      forSale: true,
      useInTreatment: false,
      notes: 'test message for para',
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/stock/items');
    expect(created.id, '9f8312b0-58fb-4188-af21-dab403cd3e9e');
    expect(created.taxType, 'zero');
    expect(created.salePrice, 100);
  });

  test('fetchItemDetail parses levels and qty', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<String, dynamic>{
        ..._sampleItem,
        'levels': <dynamic>[],
        'qty': '0.00',
      });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final detail = await service.fetchItemDetail(
      '9f8312b0-58fb-4188-af21-dab403cd3e9e',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(
      adapter.lastOptions?.path,
      '/stock/items/9f8312b0-58fb-4188-af21-dab403cd3e9e',
    );
    expect(detail.qty, 0);
    expect(detail.levels, isEmpty);
  });

  test('updateItem sends PATCH /stock/items/{id} and parses', () async {
    final patched = <String, dynamic>{
      ..._sampleItem,
      'sale_price': '120.00',
      'tax_type': 'vat13',
      'reorder_level': '5.00',
    };
    final adapter = _RecordingAdapter()..responseBody = jsonEncode(patched);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final updated = await service.updateItem(
      id: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
      salePrice: 120,
      taxType: 'vat13',
      reorderLevel: 5,
    );

    expect(adapter.lastOptions?.method, 'PATCH');
    expect(updated.salePrice, 120);
    expect(updated.taxType, 'vat13');
    expect(updated.reorderLevel, 5);
  });

  test('setOpeningStock sends POST /stock/items/{id}/opening', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_sampleOpening);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final movement = await service.setOpeningStock(
      id: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      qty: 12,
      cost: 100,
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/stock/items/9f8312b0-58fb-4188-af21-dab403cd3e9e/opening',
    );
    expect(movement.kindLabel, 'Opening stock');
    expect(movement.balance, 12);
    expect(movement.unitCost, 100);
  });

  test('fetchItemMovements parses GET /stock/items/{id}/movements', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(<Map<String, dynamic>>[_sampleOpening]);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final movements = await service.fetchItemMovements(
      id: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(
      adapter.lastOptions?.path,
      '/stock/items/9f8312b0-58fb-4188-af21-dab403cd3e9e/movements',
    );
    expect(movements.single.kind, 'opening');
    expect(movements.single.qty, 12);
    expect(movements.single.dateBs, '2083-09-16');
  });

  test('adjustItemStock sends POST /stock/items/{id}/adjust', () async {
    final adapter = _RecordingAdapter()
      ..statusCode = 201
      ..responseBody = jsonEncode(_sampleAdjust);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = StockApiService(client: ApiClient(dio: dio));

    final adjusted = await service.adjustItemStock(
      id: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      reason: 'count',
      note: 'asdf',
      counted: 50,
    );

    expect(adapter.lastOptions?.method, 'POST');
    expect(
      adapter.lastOptions?.path,
      '/stock/items/9f8312b0-58fb-4188-af21-dab403cd3e9e/adjust',
    );
    expect(adapter.lastOptions?.data, <String, dynamic>{
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'reason': 'count',
      'note': 'asdf',
      'counted': '50.00',
    });
    expect(adjusted.kind, 'adjust');
    expect(adjusted.reasonLabel, 'Stock count correction');
    expect(adjusted.qty, 38);
    expect(adjusted.balance, 50);
  });

  testWidgets('StockItemDetailSheet renders cleanly at 320x568 @1.3x', (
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
            child: StockItemDetailSheet(
              itemId: '9f8312b0-58fb-4188-af21-dab403cd3e9e',
              itemName: 'para',
              apiService: _FakeStockApi(),
              categoryOptions: const <AppDropdownOption<String>>[
                AppDropdownOption<String>(
                  value: 'a3aef76a-cf8d-4235-8893-a5dfbd534c27',
                  label: 'Medicines',
                ),
              ],
              taxOptions: const <AppDropdownOption<String>>[
                AppDropdownOption<String>(
                  value: 'zero',
                  label: '0% (Zero-rated)',
                ),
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

    expect(find.text('Medicines'), findsOneWidget);
    expect(find.text('Edit item'), findsOneWidget);
    expect(find.text('Opening stock'), findsNWidgets(2));
    expect(find.text('Adjust stock'), findsOneWidget);
    expect(find.text('STOCK MOVEMENTS'), findsOneWidget);
    expect(find.text('Adjustment'), findsOneWidget);
    expect(find.text('Stock count correction · asdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
