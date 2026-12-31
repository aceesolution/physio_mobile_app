import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/reports/pages/report_detail_page.dart';
import 'package:physiotherapy/features/reports/pages/reports_page.dart';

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

const List<ReportGroupViewModel> _testGroups = <ReportGroupViewModel>[
  ReportGroupViewModel(
    id: 'patients',
    title: 'Patients',
    items: <ReportCatalogItem>[
      ReportCatalogItem(
        id: 'new_patients',
        title: 'New patients',
        subtitle: 'Everyone registered in the period.',
        groupId: 'patients',
      ),
      ReportCatalogItem(
        id: 'by_source',
        title: 'Patients by source',
        groupId: 'patients',
      ),
    ],
  ),
  ReportGroupViewModel(
    id: 'finance',
    title: 'Finance',
    items: <ReportCatalogItem>[
      ReportCatalogItem(
        id: 'sales_register',
        title: 'Sales register (with credit notes)',
        groupId: 'finance',
      ),
    ],
  ),
];

const List<ReportColumnViewModel> _testColumns = <ReportColumnViewModel>[
  ReportColumnViewModel(id: 'registered', label: 'Registered (BS)'),
  ReportColumnViewModel(id: 'patient_id', label: 'Patient ID'),
  ReportColumnViewModel(id: 'name', label: 'Name'),
  ReportColumnViewModel(id: 'gender', label: 'Gender'),
  ReportColumnViewModel(id: 'age', label: 'Age', isNumeric: true),
  ReportColumnViewModel(id: 'phone', label: 'Phone'),
  ReportColumnViewModel(id: 'district', label: 'District'),
  ReportColumnViewModel(id: 'came_via', label: 'Came via'),
];

const List<ReportRowViewModel> _testRows = <ReportRowViewModel>[
  ReportRowViewModel(
    id: 'r1',
    title: 'Test Patient One',
    subtitle: '83F-0001 · 2083-09-10',
    values: <String>[
      '2083-09-10',
      '83F-0001',
      'Test Patient One',
      'Male',
      '45',
      '9800000001',
      'Kathmandu',
      'Self / walk-in',
    ],
  ),
  ReportRowViewModel(
    id: 'r2',
    title: 'Test Patient Two',
    subtitle: '83F-0002 · 2083-09-12',
    values: <String>[
      '2083-09-12',
      '83F-0002',
      'Test Patient Two',
      'Female',
      '29',
      '9800000002',
      'Lalitpur',
      'Website',
    ],
  ),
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
    'ReportsPage (empty)': const ReportsPage(),
    'ReportsPage (populated)': const ReportsPage(groups: _testGroups),
    'ReportsPage (loading)': const ReportsPage(isLoading: true),
    'ReportsPage (error)': const ReportsPage(
      errorMessage: 'Unable to load reports.',
    ),
    'ReportDetailPage (empty)': const ReportDetailPage(
      title: 'New patients',
      description: 'Everyone registered in the period.',
    ),
    'ReportDetailPage (cards)': const ReportDetailPage(
      title: 'New patients',
      description: 'Everyone registered in the period.',
      periodOptions: <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'p1', label: 'Period 1'),
      ],
      selectedPeriodId: 'p1',
      dateRangeText: '2083-09-01 to 2083-09-16 BS',
      columns: _testColumns,
      rows: _testRows,
      totals: <ReportTotalItem>[
        ReportTotalItem(label: 'Patients', value: '2'),
      ],
    ),
    'ReportDetailPage (table)': const ReportDetailPage(
      title: 'New patients',
      description: 'Everyone registered in the period.',
      periodOptions: <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'p1', label: 'Period 1'),
      ],
      selectedPeriodId: 'p1',
      dateRangeText: '2083-09-01 to 2083-09-16 BS',
      columns: _testColumns,
      rows: _testRows,
      totals: <ReportTotalItem>[
        ReportTotalItem(label: 'Patients', value: '2'),
      ],
      initialTableMode: true,
    ),
    'ReportDetailPage (loading)': const ReportDetailPage(
      title: 'New patients',
      isLoading: true,
    ),
    'ReportDetailPage (error)': const ReportDetailPage(
      title: 'New patients',
      errorMessage: 'Unable to load report.',
    ),
  };

  for (final entry in targets.entries) {
    for (final vp in _viewports) {
      testWidgets('Reports responsive: ${entry.key} ${vp.name}', (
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

  testWidgets('ReportDetailPage toggles between Cards and Table views', (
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
        const ReportDetailPage(
          title: 'New patients',
          columns: _testColumns,
          rows: _testRows,
        ),
        1.0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsNothing);
    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);

    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsNothing);
  });

  testWidgets('ReportsPage search filters report catalog', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _wrap(const ReportsPage(groups: _testGroups), 1.0),
    );
    await tester.pumpAndSettle();

    expect(find.text('New patients'), findsOneWidget);
    expect(find.text('Sales register (with credit notes)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'sales');
    await tester.pumpAndSettle();

    expect(find.text('New patients'), findsNothing);
    expect(find.text('Sales register (with credit notes)'), findsOneWidget);
  });
}
