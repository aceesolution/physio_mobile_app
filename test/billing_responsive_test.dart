import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/billing/pages/bill_detail_page.dart';
import 'package:physiotherapy/features/billing/pages/billing_page.dart';
import 'package:physiotherapy/features/billing/pages/new_bill_page.dart';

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

const List<BillingBillItem> _testBills = <BillingBillItem>[
  BillingBillItem(
    id: 'b-1',
    billNumber: 'INV-0001',
    dateText: '2083-09-16 BS',
    patientName: 'Sample Patient One',
    patientCode: '83F-0001',
    totalText: 'Rs. 1,350.00',
    dueText: '—',
    statusLabel: 'Paid',
    statusTone: StatusTone.success,
  ),
  BillingBillItem(
    id: 'b-2',
    billNumber: 'INV-0002',
    dateText: '2083-09-15 BS',
    patientName: 'Sample Patient Two With A Longer Name',
    patientCode: '83F-0002',
    totalText: 'Rs. 900.00',
    dueText: 'Rs. 400.00',
    hasDue: true,
    statusLabel: 'Part paid',
    statusTone: StatusTone.warning,
  ),
  BillingBillItem(
    id: 'b-3',
    billNumber: 'INV-0003',
    dateText: '2083-09-15 BS',
    patientName: 'Sample Patient Three',
    patientCode: '83F-0003',
    totalText: 'Rs. 300.00',
    dueText: 'Rs. 300.00',
    hasDue: true,
    statusLabel: 'Unpaid',
    statusTone: StatusTone.danger,
  ),
];

const List<BillingPackageItem> _testPackages = <BillingPackageItem>[
  BillingPackageItem(
    id: 'p-1',
    patientName: 'Sample Patient One',
    patientCode: '83F-0001',
    packageName: '10 physiotherapy sessions',
    leftText: '5/10',
    validTillText: '2083-11-11 BS',
    progress: 0.5,
  ),
];

const BillingBillDetail _testDetail = BillingBillDetail(
  id: 'b-1',
  invoiceNumber: 'INV-0001',
  statusLabel: 'Paid',
  statusTone: StatusTone.success,
  patientName: 'Sample Patient One',
  patientCode: '83F-0001',
  patientPhone: '9800000000',
  metaText: '2083-09-16 BS · FY 2083/84 · by Staff',
  items: <BillingLineItem>[
    BillingLineItem(
      id: 'i-1',
      name: 'Home visit',
      qtyText: '1',
      rateText: 'Rs. 1,500.00',
      discountText: 'Rs. 150.00',
      amountText: 'Rs. 1,350.00',
    ),
  ],
  payments: <BillingPaymentItem>[
    BillingPaymentItem(
      id: 'pay-1',
      modeLabel: 'Cash',
      metaText: '2083-09-16 BS · Staff',
      amountText: 'Rs. 1,350.00',
    ),
  ],
  summaryRows: <BillingSummaryRow>[
    BillingSummaryRow(label: 'Subtotal', value: 'Rs. 1,500.00'),
    BillingSummaryRow(
      label: 'Discount (General)',
      value: '-Rs. 150.00',
      isNegative: true,
    ),
    BillingSummaryRow(label: 'Non-taxable', value: 'Rs. 1,350.00'),
  ],
  totalText: 'Rs. 1,350.00',
  paidText: 'Rs. 1,350.00',
  balanceLabel: 'Fully paid',
  balanceText: 'Rs. 0.00',
  isFullyPaid: true,
  amountInWords: 'One Thousand Three Hundred Fifty Rupees Only',
);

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
    'BillingPage (empty)': const BillingPage(),
    'BillingPage (bills)': BillingPage(
      kpiBilledText: 'Rs. 2,550.00',
      kpiDueText: 'Rs. 700.00',
      kpiBillCount: 3,
      kpiHasDue: true,
      selectedTab: BillingTab.all,
      bills: _testBills,
      onNewBillTap: () {},
    ),
    'BillingPage (packages)': const BillingPage(
      selectedTab: BillingTab.packages,
      packages: _testPackages,
    ),
    'BillingPage (loading)': const BillingPage(isLoading: true),
    'BillingPage (error)': const BillingPage(
      errorMessage: 'Unable to load bills.',
    ),
    'NewBillPage (empty)': const NewBillPage(),
    'NewBillPage (populated expanded)': NewBillPage(
      patientName: 'Sample Patient One',
      patientMeta: '83F-0001 · 9800000000',
      lines: const <BillingLineItem>[
        BillingLineItem(
          id: 'l-1',
          name: 'Home visit',
          qtyText: '1',
          rateText: 'Rs. 1,500.00',
          discountText: 'Rs. 150.00',
          amountText: 'Rs. 1,350.00',
        ),
      ],
      totalText: 'Rs. 1,350.00',
      amountInWords: 'One Thousand Three Hundred Fifty Rupees Only',
      payments: const <NewBillPaymentDraft>[
        NewBillPaymentDraft(id: 'pd-1', amountText: '1350'),
      ],
      fullAmountLabel: 'Full amount (Rs. 1,350.00)',
      balanceNote: 'Fully paid.',
      initiallyShowBuyerDetails: true,
      onDiscardDraft: () {},
      onIssueBill: () {},
      onRemoveLine: (_) {},
      onRemovePayment: (_) {},
    ),
    'BillDetailPage (populated)': BillDetailPage(
      detail: _testDetail,
      onPrintTap: () {},
      onPdfTap: () {},
      onSendSmsTap: () {},
      onCreditNoteTap: () {},
    ),
    'BillDetailPage (loading)': const BillDetailPage(isLoading: true),
    'BillDetailPage (error)': const BillDetailPage(
      errorMessage: 'Unable to load bill.',
    ),
  };

  for (final entry in targets.entries) {
    for (final vp in _viewports) {
      testWidgets('Billing responsive: ${entry.key} ${vp.name}', (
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
          if (entry.key.contains('(loading)')) {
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

  testWidgets('BillingPage switches tabs and NewBillPage toggles buyer details',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    BillingTab? tappedTab;
    await tester.pumpWidget(
      _wrap(
        BillingPage(onTabChanged: (tab) => tappedTab = tab),
        1.0,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Packages'));
    await tester.tap(find.text('Packages'));
    await tester.pumpAndSettle();
    expect(tappedTab, BillingTab.packages);
    expect(find.text('No active packages'), findsOneWidget);

    await tester.pumpWidget(_wrap(const NewBillPage(), 1.0));
    await tester.pumpAndSettle();

    expect(find.text('PAN number'), findsNothing);
    await tester.ensureVisible(find.text('Buyer details (company / PAN)'));
    await tester.tap(find.text('Buyer details (company / PAN)'));
    await tester.pumpAndSettle();
    expect(find.text('PAN number'), findsOneWidget);
  });
}
