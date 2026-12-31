import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/network/api_exception.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/stock/data/stock_api_service.dart';
import 'package:physiotherapy/features/stock/data/stock_view_models.dart';
import 'package:physiotherapy/features/stock/widgets/add_stock_item_sheet.dart';
import 'package:physiotherapy/features/stock/widgets/add_supplier_sheet.dart';
import 'package:physiotherapy/features/stock/widgets/new_purchase_sheet.dart';

class _ErrorAdapter implements HttpClientAdapter {
  _ErrorAdapter(this.statusCode, this.body);

  final int statusCode;
  final Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  test('StockApiService throws ApiException on GET/POST/PATCH errors', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = _ErrorAdapter(
        400,
        <String, dynamic>{'detail': 'Invalid request.'},
      );
    final service = StockApiService(client: ApiClient(dio: dio));

    await expectLater(
      service.fetchStock(),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      service.createItem(name: 'para', unit: 'pcs', salePrice: 100),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      service.updateItem(id: 'item-1', salePrice: 120),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      service.createSupplier(name: 'ram'),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      service.updateSupplier(id: 'sup-1', name: 'ram'),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      service.voidSupplierPayment(paymentId: 'pay-1', reason: 'dup'),
      throwsA(isA<ApiException>()),
    );
  });

  testWidgets('AddStockItemSheet validates required fields and emits form data', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AddStockItemFormData? emitted;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              emitted = await AddStockItemSheet.show(
                context,
                categoryOptions: const <AppDropdownOption<String>>[
                  AppDropdownOption<String>(value: 'cat-1', label: 'Medicines'),
                ],
                taxOptions: const <AppDropdownOption<String>>[
                  AppDropdownOption<String>(value: 'vat13', label: 'VAT 13%'),
                ],
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Submit empty -> validation errors
    final submitBtn = find.widgetWithText(AppButton, 'Add item');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter item name.'), findsOneWidget);
    expect(find.text('Enter unit.'), findsOneWidget);
    expect(find.text('Enter a valid sale price.'), findsOneWidget);

    // Fill valid required fields -> pops with payload
    await tester.enterText(
      find.widgetWithText(TextField, '').first,
      'Knee Brace',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'pcs'),
      'pcs',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Rs. 0.00'),
      '850',
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(emitted, isNotNull);
    expect(emitted!.name, 'Knee Brace');
    expect(emitted!.unit, 'pcs');
    expect(emitted!.salePrice, 850);
  });

  testWidgets('AddSupplierSheet validates name and emits form data', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AddSupplierFormData? emitted;
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              emitted = await AddSupplierSheet.show(context);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final saveBtn = find.widgetWithText(AppButton, 'Save');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter supplier name.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Ortho Traders');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(emitted, isNotNull);
    expect(emitted!.name, 'Ortho Traders');
  });

  testWidgets('NewPurchaseSheet validates empty lines & computes subtotal', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _wrap(
        const Padding(
          padding: EdgeInsets.all(16),
          child: NewPurchaseSheet(
            supplierOptions: <AppDropdownOption<String>>[
              AppDropdownOption<String>(value: 'sup-1', label: 'Ram'),
            ],
            itemOptions: <AppDropdownOption<String>>[
              AppDropdownOption<String>(value: 'item-1', label: 'Para'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final saveBtn = find.widgetWithText(AppButton, 'Save purchase');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();
    expect(
      find.text('Add at least one item line with quantity and cost.'),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextField, '1'), '5');
    await tester.enterText(find.widgetWithText(TextField, '0.00').first, '100');
    await tester.pumpAndSettle();
    expect(find.text('Rs. 500.00'), findsWidgets);
  });
}
