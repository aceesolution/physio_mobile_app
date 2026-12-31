import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/campaigns/pages/campaigns_page.dart';
import 'package:physiotherapy/features/campaigns/widgets/campaign_form_sheet.dart';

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
    'CampaignsPage (empty)': const CampaignsPage(),
    'CampaignsPage (populated)': const CampaignsPage(
      campaigns: <CampaignListItem>[
        CampaignListItem(
          id: 'c1',
          name: 'Seasonal Greeting',
          subject: 'Warm wishes from {clinic}',
          statusLabel: 'Draft',
          statusTone: StatusTone.neutral,
        ),
        CampaignListItem(
          id: 'c2',
          name: 'Physio Tips Newsletter',
          subject: 'Healthy posture advice for {name}',
          statusLabel: 'Sent',
          statusTone: StatusTone.success,
        ),
      ],
    ),
    'CampaignsPage (loading)': const CampaignsPage(isLoading: true),
    'CampaignsPage (error)': const CampaignsPage(
      errorMessage: 'Unable to load campaigns.',
    ),
    'CampaignFormSheet (empty options)': const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: CampaignFormSheet(),
      ),
    ),
    'CampaignFormSheet (with options)': const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16),
        child: CampaignFormSheet(
          templateOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 't1', label: 'Template A'),
          ],
          audienceOptions: <AppDropdownOption<String>>[
            AppDropdownOption<String>(
              value: 'all',
              label: 'Everyone who agreed to news',
            ),
          ],
          initialAudienceId: 'all',
        ),
      ),
    ),
  };

  for (final entry in targets.entries) {
    for (final vp in _viewports) {
      testWidgets('Campaigns responsive: ${entry.key} ${vp.name}', (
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

  testWidgets('CampaignFormSheet validates required fields and emits data', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    CampaignFormData? emitted;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                emitted = await CampaignFormSheet.show(
                  context,
                  audienceOptions: const <AppDropdownOption<String>>[
                    AppDropdownOption<String>(
                      value: 'all',
                      label: 'Everyone who agreed to news',
                    ),
                  ],
                  initialAudienceId: 'all',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
        1.0,
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final submitBtn = find.widgetWithText(AppButton, 'Save and preview');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter campaign name.'), findsOneWidget);
    expect(find.text('Enter email subject.'), findsOneWidget);
    expect(find.text('Enter campaign message.'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Clinic Newsletter');
    await tester.enterText(fields.at(1), 'Hello from {clinic}');
    await tester.enterText(fields.at(2), 'Hi {name}, stay healthy!');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(emitted, isNotNull);
    expect(emitted!.name, 'Clinic Newsletter');
    expect(emitted!.subject, 'Hello from {clinic}');
    expect(emitted!.message, 'Hi {name}, stay healthy!');
    expect(emitted!.audienceId, 'all');
  });
}
