import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/referrals/data/referrals_api_service.dart';
import 'package:physiotherapy/features/referrals/pages/referrals_page.dart';

const Map<String, dynamic> _sampleSettings = <String, dynamic>{
  'share_diagnosis': true,
  'share_plan': true,
  'share_progress': true,
  'share_attendance': true,
  'share_discharge': true,
  'progress_every': 6,
  'drop_after_days': 21,
  'sms_doctors': false,
  'sms_language': 'en',
  'monthly_email': true,
};

const Map<String, dynamic> _samplePatchedSettings = <String, dynamic>{
  'share_diagnosis': true,
  'share_plan': true,
  'share_progress': true,
  'share_attendance': true,
  'share_discharge': true,
  'progress_every': 8,
  'drop_after_days': 20,
  'sms_doctors': false,
  'sms_language': 'en',
  'monthly_email': true,
};

const List<Map<String, dynamic>> _sampleTemplates = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': '2c7b7028-d0f3-4447-8225-8c549d159fee',
    'key': 'doctor.alert',
    'label': 'Doctor: red flag / referred back',
    'channel': 'sms',
    'lang': 'en',
    'body':
        '{clinic_name}: Dr. {doctor_name}, please look at the update on your patient {patient_name} soon: {link}',
    'active': true,
    'variables': <String>[
      'doctor_name',
      'patient_name',
      'clinic_name',
      'status',
      'link',
    ],
  },
  <String, dynamic>{
    'id': '014fc13b-6995-4683-8a01-b3bbcf3786a0',
    'key': 'doctor.alert',
    'label': 'Doctor: red flag / referred back',
    'channel': 'sms',
    'lang': 'ne',
    'body':
        '{clinic_name}: डा. {doctor_name}, तपाईंको बिरामी {patient_name} बारे जरुरी जानकारी हेर्नुहोस्: {link}',
    'active': true,
    'variables': <String>[
      'doctor_name',
      'patient_name',
      'clinic_name',
      'status',
      'link',
    ],
  },
];

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastOptions;
  String responseBody = '{}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;
    return ResponseBody.fromString(
      responseBody,
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('fetchReferralSettings sends GET /settings/referrals & parses',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleSettings);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final settings = await service.fetchReferralSettings();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/settings/referrals');
    expect(settings.shareDiagnosis, isTrue);
    expect(settings.progressEvery, 6);
    expect(settings.dropAfterDays, 21);
    expect(settings.smsDoctors, isFalse);
    expect(settings.smsLanguage, 'en');
    expect(settings.monthlyEmail, isTrue);
  });

  test('updateReferralSettings sends PATCH /settings/referrals & parses',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_samplePatchedSettings);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final updated = await service.updateReferralSettings(
      progressEvery: 8,
      dropAfterDays: 20,
    );

    expect(adapter.lastOptions?.method, 'PATCH');
    expect(adapter.lastOptions?.path, '/settings/referrals');
    expect(adapter.lastOptions?.data, <String, dynamic>{
      'progress_every': 8,
      'drop_after_days': 20,
    });
    expect(updated.progressEvery, 8);
    expect(updated.dropAfterDays, 20);
  });

  test(
      'fetchNotificationTemplates sends group=doctor query & parses variants',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleTemplates);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final templates = await service.fetchNotificationTemplates(group: 'doctor');

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/settings/notification-templates');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'group': 'doctor',
    });
    expect(templates.length, 2);
    expect(templates.first.key, 'doctor.alert');
    expect(templates.first.lang, 'en');
    expect(templates.last.lang, 'ne');
    expect(templates.first.variables, contains('clinic_name'));
  });

  test(
      'updateNotificationTemplate sends PATCH with body and active flag',
      () async {
    final updatedJson = <String, dynamic>{
      ..._sampleTemplates.first,
      'body': 'Updated body',
      'active': false,
    };
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(updatedJson);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = ReferralsApiService(client: ApiClient(dio: dio));

    final updated = await service.updateNotificationTemplate(
      id: '2c7b7028-d0f3-4447-8225-8c549d159fee',
      body: 'Updated body',
      active: false,
    );

    expect(adapter.lastOptions?.method, 'PATCH');
    expect(
      adapter.lastOptions?.path,
      '/settings/notification-templates/2c7b7028-d0f3-4447-8225-8c549d159fee',
    );
    expect(adapter.lastOptions?.data, <String, dynamic>{
      'body': 'Updated body',
      'active': false,
    });
    expect(updated.body, 'Updated body');
    expect(updated.active, isFalse);
  });

  testWidgets('Sharing tab populated with real templates fits 320x568 @1.3x', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    ReferralSmsTemplateSavePayload? savedPayload;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: ClampedTextScale(child: child ?? const SizedBox.shrink()),
        ),
        home: ReferralsPage(
          initialTab: ReferralsTab.sharing,
          sharingSettings: const ReferralSharingSettings(
            shareDiagnosis: true,
            shareTreatmentPlan: true,
            shareProgressCharts: true,
            shareAttendance: true,
            shareDischargeSummary: true,
            emailMonthlySummary: true,
            progressReportEverySessions: 6,
            markDroppedAfterDays: 21,
            sendSmsToDoctors: false,
            smsLanguageId: 'en',
          ),
          smsLanguageOptions: const <AppDropdownOption<String>>[
            AppDropdownOption<String>(value: 'en', label: 'English'),
            AppDropdownOption<String>(value: 'ne', label: 'Nepali'),
          ],
          smsTemplates: const <ReferralSmsTemplateGroup>[
            ReferralSmsTemplateGroup(
              id: 'doctor.alert',
              title: 'Doctor: red flag / referred back',
              tokensHint:
                  'You can use: {doctor_name} {patient_name} {clinic_name} {status} {link}',
              variants: <ReferralSmsTemplateVariant>[
                ReferralSmsTemplateVariant(
                  id: '2c7b7028-d0f3-4447-8225-8c549d159fee',
                  languageLabel: 'English',
                  body:
                      '{clinic_name}: Dr. {doctor_name}, please look at the update on your patient {patient_name} soon: {link}',
                  enabled: true,
                ),
                ReferralSmsTemplateVariant(
                  id: '014fc13b-6995-4683-8a01-b3bbcf3786a0',
                  languageLabel: 'Nepali',
                  body:
                      '{clinic_name}: डा. {doctor_name}, तपाईंको बिरामी {patient_name} बारे जरुरी जानकारी हेर्नुहोस्: {link}',
                  enabled: true,
                ),
              ],
            ),
          ],
          onSaveSmsTemplate: (payload) => savedPayload = payload,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('SMS wording'),
      300,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Doctor: red flag / referred back'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Nepali text: 70 per SMS'),
      300,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();

    final saveButtons = find.widgetWithText(AppButton, 'Save');
    await tester.tap(saveButtons.last);
    await tester.pumpAndSettle();

    expect(
      savedPayload?.variantId,
      '014fc13b-6995-4683-8a01-b3bbcf3786a0',
    );
    expect(savedPayload?.enabled, isTrue);
    expect(tester.takeException(), isNull);
  });
}
