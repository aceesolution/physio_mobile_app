import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/stock/pages/stock_page.dart';
import 'package:physiotherapy/features/stock/widgets/add_stock_item_sheet.dart';
import 'package:physiotherapy/features/stock/widgets/add_supplier_sheet.dart';
import 'package:physiotherapy/features/stock/widgets/new_purchase_sheet.dart';

class _ViewportCase {
  const _ViewportCase(this.name, this.size, {this.textScale = 1.0});

  final String name;
  final Size size;
  final double textScale;
}

const List<_ViewportCase> _viewports = <_ViewportCase>[
  _ViewportCase('iPhone SE 1st (320x568)', Size(320, 568)),
  _ViewportCase('Small Android (360x640)', Size(360, 640)),
  _ViewportCase('iPhone SE 2nd (375x667)', Size(375, 667)),
  _ViewportCase('iPhone 14 (390x844)', Size(390, 844)),
  _ViewportCase('Pixel 7 (412x915)', Size(412, 915)),
  _ViewportCase('iPhone 15 Pro Max (430x932)', Size(430, 932)),
  _ViewportCase('Compact 320x568 @1.3x', Size(320, 568), textScale: 1.3),
  _ViewportCase('Short Android 360x640 @1.3x', Size(360, 640), textScale: 1.3),
  _ViewportCase('Regular 390x844 @1.3x', Size(390, 844), textScale: 1.3),
];

Widget _wrap(Widget child, double textScale) {
  return MaterialApp(
    theme: AppTheme.light(),
    builder: (context, widget) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
      ),
      child: ClampedTextScale(child: widget ?? const SizedBox.shrink()),
    ),
    home: child,
  );
}

void main() {
  final targets = <String, Widget>{
    'Stock tab (empty)': const StockPage(initialTab: StockTab.stock),
    'Stock tab (populated)': const StockPage(
      initialTab: StockTab.stock,
      lowStockCount: 1,
      totalValueAtCost: 1250,
      items: <StockItemViewModel>[
        StockItemViewModel(
          id: 'item-1',
          name: 'Lumbar Support Belt Large',
          sku: 'LSB-L-001',
          categoryName: 'Supports & Braces',
          quantityText: '1',
          unit: 'pcs',
          reorderAtText: '10',
          salePrice: 1200,
          valueCost: 100,
          isLowStock: true,
        ),
        StockItemViewModel(
          id: 'item-2',
          name: 'Kinesiology Tape 5m',
          categoryName: 'Consumables',
          quantityText: '23',
          unit: 'roll',
          reorderAtText: '5',
          salePrice: 450,
          valueCost: 1150,
        ),
      ],
    ),
    'Purchases tab (empty)': const StockPage(initialTab: StockTab.purchases),
    'Purchases tab (populated)': const StockPage(
      initialTab: StockTab.purchases,
      purchases: <StockPurchaseViewModel>[
        StockPurchaseViewModel(
          id: 'pur-1',
          purchaseNumber: 'PUR-8384-0001',
          supplierBillNo: '1234567890',
          dateText: '2083-09-15',
          supplierName: 'Kathmandu Medical Supplies Pvt. Ltd.',
          totalAmount: 100,
          dueAmount: 0,
          isPaid: true,
        ),
        StockPurchaseViewModel(
          id: 'pur-2',
          purchaseNumber: 'PUR-8384-0002',
          supplierBillNo: 'INV-8891',
          dateText: '2083-09-16',
          supplierName: 'Himalayan Ortho Traders',
          totalAmount: 15000,
          dueAmount: 5000,
        ),
      ],
    ),
    'Suppliers tab (empty)': const StockPage(initialTab: StockTab.suppliers),
    'Suppliers tab (populated)': const StockPage(
      initialTab: StockTab.suppliers,
      suppliers: <StockSupplierViewModel>[
        StockSupplierViewModel(
          id: 'sup-1',
          name: 'Kathmandu Medical Supplies Pvt. Ltd.',
          phone: '9876000000',
          pan: '123456',
          address: 'Tripureshwor, Kathmandu',
          dueAmount: 0,
        ),
        StockSupplierViewModel(
          id: 'sup-2',
          name: 'Himalayan Ortho Traders',
          phone: '9801122334',
          pan: '601234567',
          address: 'Damak 11, Jhapa',
          dueAmount: 5000,
        ),
      ],
    ),
    'Stock loading skeleton': const StockPage(isLoading: true),
    'Stock error state': const StockPage(
      errorMessage: 'Unable to load stock right now.',
    ),
    'AddStockItemSheet': const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: AddStockItemSheet(
          categoryOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'cat-1', label: 'Braces'),
          ],
          taxOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'vat13', label: 'VAT 13%'),
          ],
        ),
      ),
    ),
    'NewPurchaseSheet': const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: NewPurchaseSheet(
          supplierOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'sup-1', label: 'Supplier A'),
          ],
          itemOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'item-1', label: 'Tape'),
          ],
          paymentModeOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'cash', label: 'Cash'),
          ],
        ),
      ),
    ),
    'AddSupplierSheet': const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: AddSupplierSheet(),
      ),
    ),
  };

  for (final entry in targets.entries) {
    for (final vp in _viewports) {
      testWidgets('Stock responsive: ${entry.key} ${vp.name}', (
        WidgetTester tester,
      ) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = vp.size;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final errors = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (details) => errors.add(details);

        try {
          await tester.pumpWidget(_wrap(entry.value, vp.textScale));
          if (entry.key == 'Stock loading skeleton') {
            await tester.pump(const Duration(milliseconds: 200));
          } else {
            await tester.pumpAndSettle();
          }
        } finally {
          FlutterError.onError = prevOnError;
        }

        final overflowErrors = errors
            .map((e) => e.exceptionAsString())
            .where((msg) => msg.contains('overflowed'))
            .toList();

        expect(
          overflowErrors,
          isEmpty,
          reason: 'Overflow on ${entry.key} @ ${vp.name}: $overflowErrors',
        );
        expect(errors, isEmpty);
      });
    }
  }

  testWidgets('NewPurchaseSheet adds and removes item lines', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _wrap(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: NewPurchaseSheet(
              itemOptions: <AppDropdownOption<String>>[
                AppDropdownOption<String>(value: 'item-1', label: 'Tape'),
              ],
            ),
          ),
        ),
        1.0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove line'), findsNothing);
    await tester.ensureVisible(find.text('Add a line'));
    await tester.tap(find.text('Add a line'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove line'), findsNWidgets(2));

    await tester.ensureVisible(find.byTooltip('Remove line').first);
    await tester.tap(find.byTooltip('Remove line').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove line'), findsNothing);
  });
}
