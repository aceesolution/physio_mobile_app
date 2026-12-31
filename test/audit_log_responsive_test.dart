import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/audit_log/pages/audit_log_page.dart';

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

const List<AuditLogEventItem> _testEvents = <AuditLogEventItem>[
  AuditLogEventItem(
    id: 'evt-1',
    actionLabel: 'Deleted',
    actionTone: StatusTone.danger,
    areaLabel: 'engagement',
    recordLabel: 'Holi greetings',
    dateText: '2083-09-16',
    timeText: '12:08',
    actorName: 'You',
    details: <AuditLogDetailField>[
      AuditLogDetailField(label: 'Email', value: 'user@example.com'),
      AuditLogDetailField(label: 'IP address', value: '172.21.0.4'),
      AuditLogDetailField(
        label: 'Device',
        value:
            'Mozilla/5.0 (Linux; Android 14; Pixel 9 Pro Fold) AppleWebKit/537.36 Chrome/159.0.0.0 Mobile Safari/537.36',
      ),
      AuditLogDetailField(
        label: 'Record',
        value: 'engagement.campaign · 5aece62a-a036-4838-b88d-f7c97b794b12',
      ),
    ],
  ),
  AuditLogEventItem(
    id: 'evt-2',
    actionLabel: 'Created',
    actionTone: StatusTone.success,
    areaLabel: 'engagement',
    recordLabel: 'Seasonal update',
    dateText: '2083-09-16',
    timeText: '12:01',
    actorName: 'You',
  ),
  AuditLogEventItem(
    id: 'evt-3',
    actionLabel: 'Changed',
    actionTone: StatusTone.info,
    areaLabel: 'engagement',
    recordLabel: 'Draft edited',
    dateText: '2083-09-16',
    timeText: '11:53',
    actorName: 'You',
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
    'AuditLogPage (empty)': const AuditLogPage(),
    'AuditLogPage (populated collapsed)': const AuditLogPage(
      totalCount: 3,
      events: _testEvents,
      calendarSystemText: 'BS',
      hasMore: true,
    ),
    'AuditLogPage (populated expanded)': const AuditLogPage(
      totalCount: 3,
      events: _testEvents,
      calendarSystemText: 'BS',
      initiallyExpandedIds: <String>{'evt-1'},
    ),
    'AuditLogPage (active filters)': AuditLogPage(
      totalCount: 3,
      events: _testEvents,
      fromDateText: '2026-12-01',
      toDateText: '2026-12-31',
      calendarSystemText: 'AD',
      onFromDateTap: () {},
      onToDateTap: () {},
      onFromDateClear: () {},
      onToDateClear: () {},
      onClearFilters: () {},
    ),
    'AuditLogPage (loading)': const AuditLogPage(isLoading: true),
    'AuditLogPage (error)': const AuditLogPage(
      errorMessage: 'Unable to load audit log.',
    ),
  };

  for (final entry in targets.entries) {
    for (final vp in _viewports) {
      testWidgets('AuditLog responsive: ${entry.key} ${vp.name}', (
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

  testWidgets('AuditLogPage toggles event details expansion', (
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
        const AuditLogPage(
          totalCount: 3,
          events: _testEvents,
        ),
        1.0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('IP address'), findsNothing);
    await tester.ensureVisible(find.text('Details'));
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('IP address'), findsOneWidget);
    expect(find.text('172.21.0.4'), findsOneWidget);

    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    expect(find.text('IP address'), findsNothing);
  });
}
