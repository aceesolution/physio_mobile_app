import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/referrals/pages/referrals_page.dart';
import 'package:physiotherapy/features/referrals/widgets/add_referral_sheet.dart';
import 'package:physiotherapy/features/referrals/widgets/create_doctor_portal_sheet.dart';

const _viewports = <({String name, Size size, double textScale})>[
  (name: '320x568', size: Size(320, 568), textScale: 1.0),
  (name: '360x640', size: Size(360, 640), textScale: 1.0),
  (name: '390x844', size: Size(390, 844), textScale: 1.0),
  (name: '412x915', size: Size(412, 915), textScale: 1.0),
  (name: '430x932', size: Size(430, 932), textScale: 1.0),
  (name: '320x568 @1.3x', size: Size(320, 568), textScale: 1.3),
];

void main() {
  for (final tab in ReferralsTab.values) {
    group('ReferralsPage (${tab.name})', () {
      for (final vp in _viewports) {
        testWidgets(vp.name, (WidgetTester tester) async {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = vp.size;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(vp.textScale),
                ),
                child: ClampedTextScale(
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
              home: ReferralsPage(initialTab: tab),
            ),
          );
          await tester.pumpAndSettle();

          if (tab == ReferralsTab.sharing) {
            final verticalScroll = find.descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            ).first;
            for (final label in const <String>[
              'SMS wording',
              'Doctor: red flag / referred back',
              'Doctor: festival greeting',
              'Doctor: portal invite',
              "Doctor: patient's status changed",
            ]) {
              await tester.scrollUntilVisible(
                find.text(label),
                300,
                scrollable: verticalScroll,
              );
              await tester.pumpAndSettle();
              expect(find.text(label), findsOneWidget);
            }
          }

          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  testWidgets('AddReferralSheet renders and validates at 320x568 @1.3x', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    AddReferralFormData? submitted;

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
            child: AddReferralSheet(
              onSubmit: (data) => submitted = data,
              onCreateDoctorPortal: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No doctors yet.'), findsOneWidget);
    expect(find.text('Create a new doctor portal'), findsOneWidget);

    await tester.ensureVisible(find.text('Add referral'));
    await tester.tap(find.text('Add referral'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter patient name.'), findsOneWidget);
    expect(submitted, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'CreateDoctorPortalSheet renders, generates password, validates at 320x568 @1.3x',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      CreateDoctorPortalFormData? created;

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
              child: CreateDoctorPortalSheet(
                onGeneratePassword: () => 'Abcd1234',
                onSubmit: (data) => created = data,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create portal'));
      await tester.tap(find.text('Create portal'));
      await tester.pumpAndSettle();
      expect(find.text('Please enter doctor name.'), findsOneWidget);
      expect(find.text('Please enter email address.'), findsOneWidget);
      expect(find.text('Please enter a password.'), findsOneWidget);
      expect(created, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}
