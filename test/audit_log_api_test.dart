import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:physiotherapy/app/theme/theme.dart';
import 'package:physiotherapy/core/network/api_client.dart';
import 'package:physiotherapy/core/network/api_exception.dart';
import 'package:physiotherapy/core/widgets/widgets.dart';
import 'package:physiotherapy/features/audit_log/data/audit_log_api_service.dart';
import 'package:physiotherapy/features/audit_log/data/audit_log_model.dart';
import 'package:physiotherapy/features/audit_log/widgets/audit_log_host.dart';

const Map<String, dynamic> _sampleOptions = <String, dynamic>{
  'actions': <String>[
    'create',
    'update',
    'delete',
    'view',
    'merge',
    'export',
    'support',
  ],
  'modules': <String>[
    'appointments',
    'billing',
    'clinical',
    'daybook',
    'engagement',
    'inventory',
    'patients',
    'referrals',
    'reports',
  ],
  'actors': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      'name': 'You',
      'email': 'you@example.com',
    },
  ],
};

const Map<String, dynamic> _sampleEventsPage1 = <String, dynamic>{
  'count': 172,
  'next': 'https://physio.kamalupreti.com.np/api/v1/audit-events?page=2',
  'previous': null,
  'results': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '56489539-71b2-4724-998a-08f9528b2a3b',
      'created_at': '2026-12-31T12:08:33.580846+05:45',
      'date_bs': '2083-09-16',
      'time': '12:08',
      'action': 'delete',
      'module': 'engagement',
      'object_type': 'engagement.campaign',
      'object_id': '5aece62a-a036-4838-b88d-f7c97b794b12',
      'object_label': 'Holi greetings',
      'changes': <String, dynamic>{},
      'reason': '',
      'actor': 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      'actor_name': 'You',
      'actor_email': 'you@example.com',
      'ip': '172.21.0.4',
      'user_agent':
          'Mozilla/5.0 (Linux; Android 14; Pixel 9 Pro Fold) AppleWebKit/537.36',
    },
    <String, dynamic>{
      'id': 'bc59307b-4a0f-4e25-9d22-fd4ae2bac23a',
      'created_at': '2026-12-31T11:10:00.617062+05:45',
      'date_bs': '2083-09-16',
      'time': '11:10',
      'action': 'delete',
      'module': 'daybook',
      'object_type': 'daybook.expense',
      'object_id': 'dd816964-6ada-4b28-9a96-95eacaa99826',
      'object_label': 'Stock purchases Rs 5211.00 (2025-12-30)',
      'changes': <String, dynamic>{
        'amount': '5211.00',
        'status': <String>['open', 'removed'],
        'retry_count': 2,
        'branches': <dynamic>[],
      },
      'reason': 'mkk',
      'actor': 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      'actor_name': 'You',
      'actor_email': 'you@example.com',
      'ip': '172.21.0.4',
      'user_agent': 'Mozilla/5.0',
    },
  ],
};

const Map<String, dynamic> _sampleEventsPage2 = <String, dynamic>{
  'count': 172,
  'next': null,
  'previous': 'https://physio.kamalupreti.com.np/api/v1/audit-events?page=1',
  'results': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '0b48a165-7c84-47aa-b65d-c023c5239eaa',
      'created_at': '2026-12-31T10:48:42.078930+05:45',
      'date_bs': '2083-09-16',
      'time': '10:48',
      'action': 'update',
      'module': 'inventory',
      'object_type': 'inventory.purchase',
      'object_id': 'cec60ed4-c917-49dc-92e3-c41e9605e0bf',
      'object_label': 'PUR-8384-0002',
      'changes': <String, dynamic>{'returned': '339.00'},
      'reason': 'expired',
      'actor': 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      'actor_name': 'You',
      'actor_email': 'you@example.com',
      'ip': '172.21.0.4',
      'user_agent': 'Mozilla/5.0',
    },
  ],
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

class _FilterCall {
  const _FilterCall({
    required this.page,
    this.action,
    this.module,
    this.actor,
    this.from,
    this.to,
    this.q,
  });

  final int page;
  final String? action;
  final String? module;
  final String? actor;
  final String? from;
  final String? to;
  final String? q;
}

class _FakeAuditLogApi extends AuditLogApiService {
  final List<_FilterCall> calls = <_FilterCall>[];
  bool failOptionsOnce = false;
  bool returnEmptyResults = false;
  Future<AuditEventsResponseModel> Function(_FilterCall call)? onFetchEvents;

  int get lastPage => calls.isEmpty ? 0 : calls.last.page;
  String? get lastAction => calls.isEmpty ? null : calls.last.action;
  String? get lastModule => calls.isEmpty ? null : calls.last.module;
  String? get lastActor => calls.isEmpty ? null : calls.last.actor;
  String? get lastFrom => calls.isEmpty ? null : calls.last.from;
  String? get lastTo => calls.isEmpty ? null : calls.last.to;
  String? get lastQ => calls.isEmpty ? null : calls.last.q;

  @override
  Future<AuditEventOptionsModel> fetchOptions() async {
    if (failOptionsOnce) {
      failOptionsOnce = false;
      throw const ApiException(message: 'Options unavailable');
    }
    return AuditEventOptionsModel.fromJson(_sampleOptions);
  }

  @override
  Future<AuditEventsResponseModel> fetchEvents({
    int page = 1,
    String? action,
    String? module,
    String? actor,
    String? from,
    String? to,
    String? q,
  }) async {
    final call = _FilterCall(
      page: page,
      action: action,
      module: module,
      actor: actor,
      from: from,
      to: to,
      q: q,
    );
    calls.add(call);
    if (onFetchEvents != null) {
      return onFetchEvents!(call);
    }
    if (returnEmptyResults) {
      return const AuditEventsResponseModel(
        count: 0,
        results: <AuditEventModel>[],
      );
    }
    if (page == 2) {
      return AuditEventsResponseModel.fromJson(_sampleEventsPage2);
    }
    return AuditEventsResponseModel.fromJson(_sampleEventsPage1);
  }
}

void main() {
  test('fetchOptions parses GET /audit-events/options', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleOptions);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = AuditLogApiService(client: ApiClient(dio: dio));

    final options = await service.fetchOptions();

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/audit-events/options');
    expect(options.actions, containsAll(<String>['create', 'update', 'delete']));
    expect(options.modules, contains('engagement'));
    expect(options.actors.single.id, 'a6b9c2f1-cad8-493d-a50d-c681e60935ff');
    expect(options.actors.single.displayLabel, 'You');
  });

  test('fetchEvents sends only non-empty query params and formats changes',
      () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleEventsPage1);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = AuditLogApiService(client: ApiClient(dio: dio));

    final page = await service.fetchEvents(
      page: 1,
      action: 'delete',
      module: 'daybook',
      actor: 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      from: '2026-12-01',
      to: '',
      q: 'Stock',
    );

    expect(adapter.lastOptions?.method, 'GET');
    expect(adapter.lastOptions?.path, '/audit-events');
    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{
      'page': 1,
      'action': 'delete',
      'module': 'daybook',
      'actor': 'a6b9c2f1-cad8-493d-a50d-c681e60935ff',
      'from': '2026-12-01',
      'q': 'Stock',
    });

    expect(page.count, 172);
    expect(page.hasNext, isTrue);
    expect(page.results.length, 2);

    final expenseEvent = page.results[1];
    expect(expenseEvent.actionLabel, 'Deleted');
    expect(expenseEvent.actionTone, StatusTone.danger);
    expect(expenseEvent.reason, 'mkk');

    final changeByField = <String, String>{
      for (final c in expenseEvent.changes) c.field: c.displayValue,
    };
    expect(changeByField['amount'], '5211.00');
    expect(changeByField['status'], 'open → removed');
    expect(changeByField['retry_count'], '2');
    expect(changeByField['branches'], '—');
  });

  test('fetchEvents omits optional empty query parameters', () async {
    final adapter = _RecordingAdapter()
      ..responseBody = jsonEncode(_sampleEventsPage2);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1'))
      ..httpClientAdapter = adapter;
    final service = AuditLogApiService(client: ApiClient(dio: dio));

    final page = await service.fetchEvents();

    expect(adapter.lastOptions?.queryParameters, <String, dynamic>{'page': 1});
    expect(page.hasNext, isFalse);
    expect(page.results.single.actionLabel, 'Updated');
    expect(page.results.single.actionTone, StatusTone.info);
  });

  testWidgets('AuditLogHost loads, expands details, and paginates at 320x568 @1.3x',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.3),
          ),
          child: ClampedTextScale(child: child ?? const SizedBox.shrink()),
        ),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    final listScrollable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );

    expect(find.text('172 events, newest first'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Holi greetings'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('Holi greetings'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Stock purchases Rs 5211.00 (2025-12-30)'),
      200,
      scrollable: listScrollable,
    );
    await tester.tap(find.text('Details').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Reason'), findsOneWidget);
    expect(find.text('mkk'), findsOneWidget);
    expect(find.text('open → removed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Load more'),
      200,
      scrollable: listScrollable,
    );
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastPage, 2);
    await tester.scrollUntilVisible(
      find.text('PUR-8384-0002'),
      200,
      scrollable: listScrollable,
    );
    expect(find.text('PUR-8384-0002'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AuditLogHost debounces search and passes q param',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'expired');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(fakeApi.lastQ, 'expired');
    expect(fakeApi.lastPage, 1);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(fakeApi.lastQ, '');
    expect(find.text('Clear filters'), findsNothing);
  });

  testWidgets('AuditLogHost filters by action, area, user and resets each',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    final actionDropdown = find.byType(DropdownButton<String>).at(0);
    final areaDropdown = find.byType(DropdownButton<String>).at(1);
    final userDropdown = find.byType(DropdownButton<String>).at(2);

    // Select Action = Deleted
    await tester.tap(actionDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deleted').last);
    await tester.pumpAndSettle();
    expect(fakeApi.lastAction, 'delete');
    expect(fakeApi.lastPage, 1);

    // Select Area = Daybook
    await tester.tap(areaDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daybook').last);
    await tester.pumpAndSettle();
    expect(fakeApi.lastAction, 'delete');
    expect(fakeApi.lastModule, 'daybook');

    // Select User = You
    await tester.tap(userDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('You').last);
    await tester.pumpAndSettle();
    expect(fakeApi.lastAction, 'delete');
    expect(fakeApi.lastModule, 'daybook');
    expect(fakeApi.lastActor, 'a6b9c2f1-cad8-493d-a50d-c681e60935ff');

    // Reset Action back to All actions while keeping Area & User
    await tester.tap(actionDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All actions').last);
    await tester.pumpAndSettle();
    expect(fakeApi.lastAction, '');
    expect(fakeApi.lastModule, 'daybook');
    expect(fakeApi.lastActor, 'a6b9c2f1-cad8-493d-a50d-c681e60935ff');

    // Load more carries active filters to page 2
    final listScrollable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.text('Load more'),
      200,
      scrollable: listScrollable,
    );
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(fakeApi.lastPage, 2);
    expect(fakeApi.lastAction, '');
    expect(fakeApi.lastModule, 'daybook');
    expect(fakeApi.lastActor, 'a6b9c2f1-cad8-493d-a50d-c681e60935ff');
  });

  testWidgets('AuditLogHost keyboard search submit fires immediately',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();
    fakeApi.calls.clear();

    await tester.enterText(find.byType(TextField), 'holi');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(fakeApi.calls.length, 1);
    expect(fakeApi.lastQ, 'holi');
    expect(fakeApi.lastPage, 1);
  });

  testWidgets('AuditLogHost X clear button sends exactly one reset request',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'holi');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(fakeApi.lastQ, 'holi');

    fakeApi.calls.clear();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(fakeApi.calls.length, 1);
    expect(fakeApi.lastQ, '');
  });

  testWidgets('AuditLogHost Clear filters does not re-apply pending search',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // Activate a filter so Clear filters is visible
    await tester.tap(find.byType(DropdownButton<String>).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deleted').last);
    await tester.pumpAndSettle();

    // Type search text and clear BEFORE debounce fires
    await tester.enterText(find.byType(TextField), 'stale');
    await tester.pump(const Duration(milliseconds: 100));
    fakeApi.calls.clear();
    await tester.tap(find.text('Clear filters'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(fakeApi.calls.length, 1);
    expect(fakeApi.lastAction, '');
    expect(fakeApi.lastQ, '');
  });

  testWidgets('AuditLogHost picks From/To AD dates and clears individually',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // Open From date picker and confirm default date
    await tester.tap(find.text('Select date').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final pickedFrom = fakeApi.lastFrom;
    expect(pickedFrom, isNotNull);
    expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(pickedFrom!), isTrue);
    expect(fakeApi.lastTo, isNull);

    // Open To date picker and confirm
    await tester.tap(find.text('Select date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final pickedTo = fakeApi.lastTo;
    expect(pickedTo, isNotNull);
    expect(fakeApi.lastFrom, pickedFrom);

    // Clear only From date
    await tester.tap(find.byTooltip('Clear from date'));
    await tester.pumpAndSettle();
    expect(fakeApi.lastFrom, isNull);
    expect(fakeApi.lastTo, pickedTo);
  });

  testWidgets('AuditLogHost ignores stale out-of-order filter responses',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final slowFirst = Completer<AuditEventsResponseModel>();
    final fakeApi = _FakeAuditLogApi();
    var firstFiltered = true;

    fakeApi.onFetchEvents = (call) async {
      if (call.action == 'delete' && firstFiltered) {
        firstFiltered = false;
        return slowFirst.future;
      }
      if (call.action == 'update') {
        return AuditEventsResponseModel.fromJson(_sampleEventsPage2);
      }
      return AuditEventsResponseModel.fromJson(_sampleEventsPage1);
    };

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    // First filter triggers slow request (skeleton shimmer runs while pending)
    await tester.tap(find.byType(DropdownButton<String>).at(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deleted').last);
    await tester.pump(const Duration(milliseconds: 300));

    // Second filter completes immediately
    await tester.tap(find.byType(DropdownButton<String>).at(0));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Updated').last);
    await tester.pumpAndSettle();
    expect(find.text('PUR-8384-0002'), findsOneWidget);

    // Now the stale first request resolves — UI must ignore it
    slowFirst.complete(AuditEventsResponseModel.fromJson(_sampleEventsPage1));
    await tester.pumpAndSettle();
    expect(find.text('PUR-8384-0002'), findsOneWidget);
    expect(find.text('Holi greetings'), findsNothing);
  });

  testWidgets('AuditLogHost shows options error with Retry and empty filter state',
      (WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakeApi = _FakeAuditLogApi()
      ..failOptionsOnce = true
      ..returnEmptyResults = true;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuditLogHost(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Options unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Options unavailable'), findsNothing);

    // Filtering with zero matches shows helpful filtered empty state
    await tester.enterText(find.byType(TextField), 'no-such-record');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('No matching events'), findsOneWidget);
    expect(find.text('Try adjusting or clearing your filters.'), findsOneWidget);
  });
}
