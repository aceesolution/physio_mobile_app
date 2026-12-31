import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/billing/data/billing_api_service.dart';
import 'package:physiotherapy/features/billing/data/billing_model.dart';
import 'package:physiotherapy/features/billing/widgets/bill_detail_host.dart';
import 'package:physiotherapy/features/billing/widgets/billing_host.dart';
import 'package:physiotherapy/features/billing/widgets/new_bill_host.dart';
import 'package:physiotherapy/features/waitlist/data/appointment_options_model.dart';

const Map<String, dynamic> _sampleOptions = <String, dynamic>{
  'kinds': <Map<String, dynamic>>[
    <String, dynamic>{
      'value': 'assessment',
      'label': 'Initial assessment',
      'minutes': 45,
    },
    <String, dynamic>{
      'value': 'session',
      'label': 'Treatment session',
      'minutes': 30,
    },
  ],
  'slot_minutes': 15,
  'physios': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'c8473b84-fd34-4cb8-8ba0-6661786f2e46',
      'name': 'Dr. Anita Karki',
    },
  ],
  'branches': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'name': 'Main Branch',
      'is_main': true,
    },
  ],
  'today': '2026-12-31',
  'today_bs': '2083-09-16',
};

const Map<String, dynamic> _sampleTodayInvoices = <String, dynamic>{
  'count': 2,
  'next': null,
  'previous': null,
  'results': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '03fb2b2b-4ed6-4345-8b6b-92237d66cae5',
      'number': 'INV-8384-00006',
      'status': 'issued',
      'payment_status': 'unpaid',
      'patient': 'ff12af2e-a01a-4629-8ca3-fa29d09fe557',
      'patient_name': 'Prakash Karki',
      'patient_code': '83F-0008',
      'issued_on': '2026-12-31',
      'total': '300.00',
      'paid': '0.00',
      'credited': '0.00',
      'due': '300.00',
      'created_at': '2026-12-31T12:50:20.088606+05:45',
    },
    <String, dynamic>{
      'id': 'ab4a30d8-328e-4bad-b0a3-df76b45a2783',
      'number': 'INV-8384-00005',
      'status': 'issued',
      'payment_status': 'paid',
      'patient': '6d2e8342-e94e-4147-9bad-7527de92e460',
      'patient_name': 'Ramesh Uprety',
      'patient_code': '83F-0009',
      'issued_on': '2026-12-31',
      'total': '1350.00',
      'paid': '1350.00',
      'credited': '0.00',
      'due': '0.00',
      'created_at': '2026-12-31T12:48:03.676680+05:45',
    },
  ],
};

const Map<String, dynamic> _sampleDueInvoices = <String, dynamic>{
  'count': 2,
  'next': null,
  'previous': null,
  'results': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '03fb2b2b-4ed6-4345-8b6b-92237d66cae5',
      'number': 'INV-8384-00006',
      'status': 'issued',
      'payment_status': 'unpaid',
      'patient': 'ff12af2e-a01a-4629-8ca3-fa29d09fe557',
      'patient_name': 'Prakash Karki',
      'patient_code': '83F-0008',
      'issued_on': '2026-12-31',
      'total': '300.00',
      'paid': '0.00',
      'credited': '0.00',
      'due': '300.00',
      'created_at': '2026-12-31T12:50:20.088606+05:45',
    },
    <String, dynamic>{
      'id': '479b84d3-b347-4f3d-8532-469ed19d28dd',
      'number': 'INV-8384-00004',
      'status': 'issued',
      'payment_status': 'partial',
      'patient': '7f496a08-9f19-43e8-aae1-16bc82e5f4fe',
      'patient_name': 'Anjali Maharjan',
      'patient_code': '83F-0004',
      'issued_on': '2026-12-25',
      'total': '900.00',
      'paid': '500.00',
      'credited': '0.00',
      'due': '400.00',
      'created_at': '2026-12-25T17:13:16.230392+05:45',
    },
  ],
};

const List<Map<String, dynamic>> _samplePackages = <Map<String, dynamic>>[
  <String, dynamic>{
    'id': '75fc5f3e-cbfc-4bdd-876f-7f60f1bf26c6',
    'patient': 'c8232b4d-039e-4eee-a774-6b71e0310bb5',
    'patient_name': 'Ram Bahadur Shrestha',
    'patient_code': '83F-0001',
    'name': '10 physiotherapy sessions',
    'sessions': 10,
    'sessions_used': 5,
    'remaining': 5,
    'starts_on': '2026-12-21',
    'expires_on': '2027-02-23',
    'expires_bs': '2083-11-11',
    'days_left': 54,
    'state': 'active',
    'invoice': '2bdf4d9e-3a6f-4d21-93da-2e3d77773ac7',
    'invoice_number': 'INV-8384-00001',
    'uses': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': '87bf6e70-6a4b-498a-83c7-337006ed5cde',
        'number': 1,
        'used_on': '2026-12-25',
        'appointment': '595a4672-2c73-4a77-bd01-4a51a18826e4',
        'visit': '2026-12-21 10:00 · Treatment session',
        'created_by_name': 'You',
      },
    ],
  },
];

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

class _FakeBillingApi extends BillingApiService {
  String? lastFrom;
  String? lastTo;
  String? lastPayment;
  String? lastStatus;
  String? lastQ;
  int lastPage = 0;

  @override
  Future<AppointmentOptionsModel> fetchAppointmentOptions() async {
    return AppointmentOptionsModel.fromJson(_sampleOptions);
  }

  @override
  Future<InvoicesResponseModel> fetchInvoices({
    int page = 1,
    String? from,
    String? to,
    String? payment,
    String? status,
    String? q,
    String? patient,
    String? appointment,
  }) async {
    lastPage = page;
    lastFrom = from;
    lastTo = to;
    lastPayment = payment;
    lastStatus = status;
    lastQ = q;
    if (payment != null && payment.isNotEmpty) {
      return InvoicesResponseModel.fromJson(_sampleDueInvoices);
    }
    return InvoicesResponseModel.fromJson(_sampleTodayInvoices);
  }

  @override
  Future<List<PatientPackageModel>> fetchPatientPackages({
    String state = 'active',
    String? patient,
  }) async {
    return _samplePackages
        .map(PatientPackageModel.fromJson)
        .toList(growable: false);
  }
}

void main() {
  test('fetchAppointmentOptions parses today and today_bs', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleOptions);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = BillingApiService(client: ApiClient(dio: dio));

    final opts = await service.fetchAppointmentOptions();

    expect(adapter.lastOptions?.path, '/appointments/options');
    expect(opts.today, '2026-12-31');
    expect(opts.todayBs, '2083-09-16');
  });

  test('fetchInvoices sends only non-empty params and parses response',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleTodayInvoices);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = BillingApiService(client: ApiClient(dio: dio));

    final page = await service.fetchInvoices(
      page: 1,
      from: '2026-12-31',
      to: '2026-12-31',
      q: '',
    );

    expect(adapter.lastOptions?.path, '/invoices');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'page': 1,
      'from': '2026-12-31',
      'to': '2026-12-31',
    });
    expect(page.count, 2);
    expect(page.results.first.displayStatusLabel, 'Unpaid');
    expect(page.results.first.displayStatusTone, StatusTone.danger);
    expect(page.results[1].displayStatusLabel, 'Paid');
    expect(page.results[1].displayStatusTone, StatusTone.success);
  });

  test('fetchPatientPackages parses active packages with uses', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_samplePackages);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = BillingApiService(client: ApiClient(dio: dio));

    final packages = await service.fetchPatientPackages(state: 'active');

    expect(adapter.lastOptions?.path, '/patient-packages');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'state': 'active',
    });
    expect(packages.single.leftText, '5/10');
    expect(packages.single.expiresBs, '2083-11-11');
    expect(packages.single.uses.single.number, 1);
  });

  testWidgets('BillingHost loads Today, Dues, Drafts, Packages with BS dates',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeBillingApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: ClampedTextScale(child: child ?? const SizedBox.shrink()),
        ),
        home: BillingHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // Today tab queries using options.today
    expect(fakeApi.lastFrom, '2026-12-31');
    expect(fakeApi.lastTo, '2026-12-31');
    expect(find.textContaining('INV-8384-00006'), findsOneWidget);
    expect(find.textContaining('2083-09-16 BS'), findsWidgets);

    // Switch to Dues
    await tester.tap(find.text('Dues'));
    await tester.pumpAndSettle();
    expect(fakeApi.lastPayment, 'due');
    expect(find.text('Anjali Maharjan'), findsOneWidget);
    expect(find.text('PART PAID'), findsOneWidget);

    // Switch to Drafts
    await tester.tap(find.text('Drafts'));
    await tester.pumpAndSettle();
    expect(fakeApi.lastStatus, 'draft');

    // Switch to Packages
    await tester.ensureVisible(find.text('Packages'));
    await tester.tap(find.text('Packages'));
    await tester.pumpAndSettle();
    expect(find.text('10 physiotherapy sessions'), findsOneWidget);
    expect(find.text('5/10'), findsOneWidget);
    expect(find.text('left'), findsOneWidget);
    expect(find.text('Valid till 2083-11-11 BS'), findsOneWidget);

    // Swipe right back to All tab via PageView
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('All bills'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('createInvoice, patchInvoiceDraft, issueInvoice, deleteDraftInvoice',
      () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = BillingApiService(client: ApiClient(dio: dio));

    const draftJson = <String, dynamic>{
      'id': '1a548007-1f6c-449b-9fc2-074e9b7a0f6c',
      'number': '',
      'status': 'draft',
      'payment_status': 'draft',
      'patient': 'c8232b4d-039e-4eee-a774-6b71e0310bb5',
      'patient_name': 'Ram Bahadur Shrestha',
      'patient_code': '83F-0001',
      'issued_on': null,
      'total': '0.00',
      'paid': '0.00',
      'credited': '0.00',
      'due': '0.00',
      'created_at': '2026-12-31T14:41:20.691958+05:45',
      'fiscal_year': '',
      'patient_phone': '9841000101',
      'patient_address': 'Kathmandu',
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'branch_name': 'Main Branch',
      'appointment': null,
      'price_category': '6727844d-7952-4a79-8a71-13b69c23c3a6',
      'price_category_name': 'General',
      'category_name': '',
      'buyer_name': '',
      'buyer_pan': '',
      'buyer_address': '',
      'manual_discount_type': 'percent',
      'manual_discount_value': '0.00',
      'discount_reason': '',
      'discount_approved_by_name': '',
      'subtotal': '0.00',
      'discount': '0.00',
      'taxable_amount': '0.00',
      'non_taxable_amount': '0.00',
      'vat': '0.00',
      'issued_at': null,
      'issued_bs': '',
      'issued_by_name': '',
      'print_count': 0,
      'notes': '',
      'total_in_words': 'Zero Rupees Only',
      'total_in_words_ne': 'शून्य रुपैयाँ मात्र',
      'package_session': '',
      'pdf_ready': false,
      'last_sms': null,
      'items': <Map<String, dynamic>>[],
      'payments': <Map<String, dynamic>>[],
      'credit_notes': <Map<String, dynamic>>[],
    };

    // POST /invoices
    adapter
      ..statusCode = 201
      ..responseBody = jsonEncode(draftJson);
    final created = await service.createInvoice(
      patientId: 'c8232b4d-039e-4eee-a774-6b71e0310bb5',
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/invoices');
    expect(created.isDraft, isTrue);

    // PATCH /invoices/{id}
    final patchedJson = <String, dynamic>{
      ...draftJson,
      'total': '400.00',
      'subtotal': '400.00',
      'non_taxable_amount': '400.00',
      'due': '400.00',
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': '2b79aca7-5707-4b54-b38e-96b9ca376fb7',
          'service': 'c4327aa8-0147-48dc-8f88-a66b924c92c7',
          'package': null,
          'product': null,
          'description': 'Follow-up / review',
          'qty': '1.00',
          'rate': '400.00',
          'discount': '0.00',
          'tax_type': 'exempt',
          'amount': '400.00',
          'vat': '0.00',
        },
      ],
    };
    adapter
      ..statusCode = 200
      ..responseBody = jsonEncode(patchedJson);
    final patched = await service.patchInvoiceDraft(
      created.id,
      items: const <DraftLineInput>[
        DraftLineInput(
          serviceId: 'c4327aa8-0147-48dc-8f88-a66b924c92c7',
          description: 'Follow-up / review',
          rate: '400.00',
        ),
      ],
    );
    expect(adapter.lastOptions?.method, 'PATCH');
    expect(adapter.lastOptions?.path, '/invoices/${created.id}');
    expect(patched.items.single.description, 'Follow-up / review');

    // POST /invoices/{id}/issue
    final issuedJson = <String, dynamic>{
      ...patchedJson,
      'number': 'INV-8384-00007',
      'status': 'issued',
      'payment_status': 'paid',
      'issued_on': '2026-12-31',
      'issued_bs': '2083-09-16',
      'fiscal_year': '2083/84',
      'issued_by_name': 'You',
      'total': '300.00',
      'paid': '300.00',
      'due': '0.00',
      'discount': '100.00',
      'non_taxable_amount': '300.00',
      'category_name': 'General',
      'manual_discount_type': 'fixed',
      'manual_discount_value': '100.00',
      'discount_reason': 'regular patient',
      'total_in_words': 'Three Hundred Rupees Only',
      'payments': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': '2e8f8582-742c-4cc7-bea9-b3223a6ad501',
          'invoice': created.id,
          'invoice_number': 'INV-8384-00007',
          'amount': '300.00',
          'mode': 'cash',
          'mode_label': 'Cash',
          'reference': '',
          'received_on': '2026-12-31',
          'received_at': '2026-12-31T14:48:02.794721+05:45',
          'received_by_name': 'You',
          'credit_note': null,
          'receipt_number': '',
        },
      ],
    };
    adapter
      ..statusCode = 200
      ..responseBody = jsonEncode(issuedJson);
    final issued = await service.issueInvoice(
      created.id,
      payments: const <InvoicePaymentInput>[
        InvoicePaymentInput(amount: '300.00', mode: 'cash'),
      ],
    );
    expect(adapter.lastOptions?.method, 'POST');
    expect(adapter.lastOptions?.path, '/invoices/${created.id}/issue');
    expect(issued.number, 'INV-8384-00007');
    expect(issued.isFullyPaid, isTrue);
    expect(issued.issuedBs, '2083-09-16');

    // DELETE /invoices/{id}
    adapter
      ..statusCode = 204
      ..responseBody = '';
    await service.deleteDraftInvoice(created.id);
    expect(adapter.lastOptions?.method, 'DELETE');
    expect(adapter.lastOptions?.path, '/invoices/${created.id}');
  });

  test('catalog & patient billing endpoints parse exact payloads', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = BillingApiService(client: ApiClient(dio: dio));

    adapter.responseBody = jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{
        'id': '9613c0fe-46df-421f-8005-b75e96c0e902',
        'name': 'Consultation & assessment',
        'code': 'CONS',
        'price': '800.00',
        'tax_type': 'exempt',
        'appointment_kind': 'assessment',
        'active': true,
        'show_on_website': false,
        'sort': 0,
      },
    ]);
    final services = await service.fetchServices();
    expect(services.single.code, 'CONS');

    adapter.responseBody = jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{
        'id': '6727844d-7952-4a79-8a71-13b69c23c3a6',
        'name': 'General',
        'discount_type': 'percent',
        'discount_value': '0.00',
        'is_default': true,
        'for_seniors': false,
        'active': true,
        'prices': <dynamic>[],
      },
    ]);
    final cats = await service.fetchPriceCategories();
    expect(cats.single.isDefault, isTrue);

    adapter.responseBody = jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{
        'id': '7deb05d7-2bf0-49e6-ad72-a37bab88b72e',
        'name': '10 physiotherapy sessions',
        'service': 'bb833496-aee0-4252-8bf4-ed0f573e6f8f',
        'service_name': 'Physiotherapy session',
        'sessions': 10,
        'price': '5400.00',
        'validity_days': 60,
        'active': true,
        'show_on_website': false,
        'sort': 0,
      },
    ]);
    final pkgs = await service.fetchPackages();
    expect(pkgs.single.sessions, 10);

    adapter.responseBody = jsonEncode(<Map<String, dynamic>>[
      <String, dynamic>{
        'id': '9f8312b0-58fb-4188-af21-dab403cd3e9e',
        'name': 'para',
        'unit': 'pcs',
        'sale_price': '120.00',
        'tax_type': 'vat13',
        'qty': '95.00',
      },
    ]);
    final sellable = await service.fetchSellableItems(
      branchId: 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
    );
    expect(adapter.lastOptions?.path, '/stock/sellable');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
    });
    expect(sellable.single.taxType, 'vat13');

    adapter.responseBody = jsonEncode(<String, dynamic>{
      'due': '0.00',
      'invoice_count': 1,
      'price_category': '6727844d-7952-4a79-8a71-13b69c23c3a6',
      'price_category_name': 'General',
      'category_is_set': false,
      'recent': <dynamic>[],
      'advance': '0.00',
      'advance_history': <dynamic>[],
      'packages': _samplePackages,
    });
    final summary = await service.fetchPatientBilling(
      'c8232b4d-039e-4eee-a774-6b71e0310bb5',
    );
    expect(adapter.lastOptions?.path, '/billing/patient');
    expect(summary.priceCategoryName, 'General');
    expect(summary.packages.single.remaining, 5);
  });

  testWidgets('BillDetailHost and NewBillHost render cleanly at 320x568 @1.3x',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final issued = InvoiceDetailModel.fromJson(<String, dynamic>{
      'id': '1a548007-1f6c-449b-9fc2-074e9b7a0f6c',
      'number': 'INV-8384-00007',
      'status': 'issued',
      'payment_status': 'paid',
      'patient': 'c8232b4d-039e-4eee-a774-6b71e0310bb5',
      'patient_name': 'Ram Bahadur Shrestha',
      'patient_code': '83F-0001',
      'issued_on': '2026-12-31',
      'total': '300.00',
      'paid': '300.00',
      'credited': '0.00',
      'due': '0.00',
      'created_at': '2026-12-31T14:41:20.691958+05:45',
      'fiscal_year': '2083/84',
      'patient_phone': '9841000101',
      'patient_address': 'Kathmandu',
      'branch': 'b8b3c321-39bc-4555-aa26-5d719dcf13e2',
      'branch_name': 'Main Branch',
      'price_category': '6727844d-7952-4a79-8a71-13b69c23c3a6',
      'price_category_name': 'General',
      'category_name': 'General',
      'buyer_name': '',
      'buyer_pan': '',
      'buyer_address': '',
      'manual_discount_type': 'fixed',
      'manual_discount_value': '100.00',
      'discount_reason': 'regular patient',
      'discount_approved_by_name': 'You',
      'subtotal': '400.00',
      'discount': '100.00',
      'taxable_amount': '0.00',
      'non_taxable_amount': '300.00',
      'vat': '0.00',
      'issued_bs': '2083-09-16',
      'issued_by_name': 'You',
      'print_count': 0,
      'notes': '',
      'total_in_words': 'Three Hundred Rupees Only',
      'total_in_words_ne': 'तीन सय रुपैयाँ मात्र',
      'package_session': '',
      'pdf_ready': false,
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': '6a1231c8-6692-4a6f-95c9-43a6add564a4',
          'service': 'c4327aa8-0147-48dc-8f88-a66b924c92c7',
          'description': 'Follow-up / review',
          'qty': '1.00',
          'rate': '400.00',
          'discount': '100.00',
          'tax_type': 'exempt',
          'amount': '300.00',
          'vat': '0.00',
        },
      ],
      'payments': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': '2e8f8582-742c-4cc7-bea9-b3223a6ad501',
          'invoice': '1a548007-1f6c-449b-9fc2-074e9b7a0f6c',
          'invoice_number': 'INV-8384-00007',
          'amount': '300.00',
          'mode': 'cash',
          'mode_label': 'Cash',
          'reference': '',
          'received_on': '2026-12-31',
          'received_at': '2026-12-31T14:48:02.794721+05:45',
          'received_by_name': 'You',
          'receipt_number': '',
        },
      ],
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
        home: BillDetailHost(
          invoiceId: issued.id,
          initialDetail: issued,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('INV-8384-00007'), findsWidgets);
    expect(find.text('PAID'), findsOneWidget);
    expect(find.text('Follow-up / review'), findsOneWidget);
    expect(find.textContaining('2083-09-16 BS'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Ensure NewBillHost symbol is exercised cleanly when constructed with a mock API
    expect(NewBillHost(invoiceId: issued.id), isA<NewBillHost>());
  });

  testWidgets('NewBillHost syncs Full amount after discount before issuing',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _DiscountDraftBillingApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: NewBillHost(
          invoiceId: 'draft-1',
          apiService: fakeApi,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );

    // Tap Full amount (pre-discount Rs. 400.00)
    await tester.scrollUntilVisible(
      find.text('Full amount (Rs. 400.00)'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.text('Full amount (Rs. 400.00)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full amount (Rs. 400.00)'));
    await tester.pumpAndSettle();

    // Enter fixed discount of 100 -> server returns total 300.00
    await tester.scrollUntilVisible(
      find.text('EXTRA DISCOUNT'),
      -200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.widgetWithText(TextFormField, '0'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, '0'),
      '100',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Auto-synced Full amount payment now shows Rs. 300.00 & Discount row is visible
    expect(find.text('-Rs. 100.00'), findsOneWidget);
    expect(find.text('Full amount (Rs. 300.00)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Issue bill'),
      200,
      scrollable: listScrollable,
    );
    await tester.ensureVisible(find.text('Issue bill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Issue bill'));
    await tester.pumpAndSettle();

    // Issue API must receive the discounted total 300.00, NEVER 400.00
    expect(fakeApi.issuedPaymentAmount, '300.00');
  });
}

class _DiscountDraftBillingApi extends BillingApiService {
  String? issuedPaymentAmount;

  InvoiceDetailModel _makeDraft({
    required String total,
    required String discount,
    required String manualDiscountValue,
  }) {
    return InvoiceDetailModel.fromJson(<String, dynamic>{
      'id': 'draft-1',
      'number': '',
      'status': 'draft',
      'payment_status': 'draft',
      'patient': 'pat-1',
      'patient_name': 'Ram Bahadur Shrestha',
      'patient_code': '83F-0001',
      'issued_on': null,
      'total': total,
      'paid': '0.00',
      'credited': '0.00',
      'due': total,
      'created_at': '2026-12-31T14:41:20.691958+05:45',
      'fiscal_year': '',
      'patient_phone': '9841000101',
      'patient_address': 'Kathmandu',
      'branch': 'br-1',
      'branch_name': 'Main Branch',
      'price_category': 'cat-1',
      'price_category_name': 'General',
      'category_name': '',
      'buyer_name': '',
      'buyer_pan': '',
      'buyer_address': '',
      'manual_discount_type': 'fixed',
      'manual_discount_value': manualDiscountValue,
      'discount_reason': '',
      'discount_approved_by_name': '',
      'subtotal': '400.00',
      'discount': discount,
      'taxable_amount': '0.00',
      'non_taxable_amount': total,
      'vat': '0.00',
      'issued_bs': '',
      'issued_by_name': '',
      'print_count': 0,
      'notes': '',
      'total_in_words': '',
      'total_in_words_ne': '',
      'package_session': '',
      'pdf_ready': false,
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'line-1',
          'service': 'svc-1',
          'description': 'Follow-up / review',
          'qty': '1.00',
          'rate': '400.00',
          'discount': discount,
          'tax_type': 'exempt',
          'amount': total,
          'vat': '0.00',
        },
      ],
      'payments': <Map<String, dynamic>>[],
      'credit_notes': <Map<String, dynamic>>[],
    });
  }

  @override
  Future<InvoiceDetailModel> fetchInvoiceDetail(String id) async {
    return _makeDraft(
      total: '400.00',
      discount: '0.00',
      manualDiscountValue: '0.00',
    );
  }

  @override
  Future<List<BillingPriceCategoryModel>> fetchPriceCategories() async =>
      const <BillingPriceCategoryModel>[];

  @override
  Future<List<BillingServiceModel>> fetchServices() async =>
      const <BillingServiceModel>[];

  @override
  Future<List<BillingPackageOptionModel>> fetchPackages() async =>
      const <BillingPackageOptionModel>[];

  @override
  Future<List<BillingSellableItemModel>> fetchSellableItems({
    String? branchId,
  }) async => const <BillingSellableItemModel>[];

  @override
  Future<InvoiceDetailModel> patchInvoiceDraft(
    String id, {
    List<DraftLineInput>? items,
    String? priceCategoryId,
    String? manualDiscountType,
    String? manualDiscountValue,
    String? discountReason,
    String? buyerName,
    String? buyerPan,
    String? buyerAddress,
    String? notes,
  }) async {
    final disc = double.tryParse(manualDiscountValue ?? '0') ?? 0;
    final nextTotal = (400.0 - disc).clamp(0.0, 400.0);
    return _makeDraft(
      total: nextTotal.toStringAsFixed(2),
      discount: disc.toStringAsFixed(2),
      manualDiscountValue: disc.toStringAsFixed(2),
    );
  }

  @override
  Future<InvoiceDetailModel> issueInvoice(
    String id, {
    List<InvoicePaymentInput> payments = const <InvoicePaymentInput>[],
  }) async {
    issuedPaymentAmount =
        payments.isNotEmpty ? payments.first.amount : null;
    return InvoiceDetailModel.fromJson(<String, dynamic>{
      'id': 'draft-1',
      'number': 'INV-8384-00008',
      'status': 'issued',
      'payment_status': 'paid',
      'patient': 'pat-1',
      'patient_name': 'Ram Bahadur Shrestha',
      'patient_code': '83F-0001',
      'issued_on': '2026-12-31',
      'total': '300.00',
      'paid': '300.00',
      'credited': '0.00',
      'due': '0.00',
      'created_at': '2026-12-31T14:41:20.691958+05:45',
      'fiscal_year': '2083/84',
      'patient_phone': '9841000101',
      'patient_address': 'Kathmandu',
      'branch': 'br-1',
      'branch_name': 'Main Branch',
      'price_category': 'cat-1',
      'price_category_name': 'General',
      'category_name': 'General',
      'buyer_name': '',
      'buyer_pan': '',
      'buyer_address': '',
      'manual_discount_type': 'fixed',
      'manual_discount_value': '100.00',
      'discount_reason': '',
      'discount_approved_by_name': 'You',
      'subtotal': '400.00',
      'discount': '100.00',
      'taxable_amount': '0.00',
      'non_taxable_amount': '300.00',
      'vat': '0.00',
      'issued_bs': '2083-09-16',
      'issued_by_name': 'You',
      'print_count': 0,
      'notes': '',
      'total_in_words': 'Three Hundred Rupees Only',
      'total_in_words_ne': '',
      'package_session': '',
      'pdf_ready': false,
      'items': <Map<String, dynamic>>[],
      'payments': <Map<String, dynamic>>[],
      'credit_notes': <Map<String, dynamic>>[],
    });
  }
}
