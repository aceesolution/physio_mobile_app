import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/dashboard_api_service.dart';
import '../data/dashboard_model.dart';
import '../pages/dashboard_page.dart';
import 'dashboard_summary_card.dart';

class DashboardHost extends StatefulWidget {
  const DashboardHost({
    this.apiService,
    this.onOpenTodayTap,
    this.onBookTap,
    this.onNewPatientTap,
    super.key,
  });

  final DashboardApiService? apiService;
  final VoidCallback? onOpenTodayTap;
  final VoidCallback? onBookTap;
  final VoidCallback? onNewPatientTap;

  @override
  State<DashboardHost> createState() => _DashboardHostState();
}

class _DashboardHostState extends State<DashboardHost> {
  late final DashboardApiService _apiService;
  DashboardModel? _dashboard;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? DashboardApiService();
    _loadDashboard();
  }

  Future<void> _loadDashboard({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final dashboard = await _apiService.fetchDashboard();
      if (!mounted) return;
      setState(() {
        _dashboard = dashboard;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load dashboard. Please try again.';
      });
    }
  }

  StatusTone _toneFromString(String raw) {
    return switch (raw.toLowerCase()) {
      'warn' || 'warning' => StatusTone.warning,
      'danger' || 'error' => StatusTone.danger,
      'success' || 'ok' => StatusTone.success,
      'info' => StatusTone.info,
      _ => StatusTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = _dashboard;
    final firstAlert = data != null && data.alerts.isNotEmpty
        ? data.alerts.first
        : null;

    final hereNow = data == null
        ? 0
        : data.today.counts.arrived + data.today.counts.inSession;

    final upcomingItems = data == null
        ? const <Widget>[]
        : data.today.upcoming
              .map(
                (item) => AppListTile(
                  title: item.patientName,
                  subtitle: <String>[
                    if (item.time.isNotEmpty) item.time,
                    if (item.status.isNotEmpty)
                      item.status.replaceAll('_', ' '),
                  ].join(' · '),
                ),
              )
              .toList();

    final myWorkRows = data == null
        ? const <Widget>[]
        : <Widget>[
            DashboardSummaryRow.text(
              label: 'Visits today',
              value: '${data.mine.doneToday} of ${data.mine.visitsToday} done',
            ),
            DashboardSummaryRow.text(
              label: 'Patients in treatment',
              value: '${data.mine.activeEpisodes}',
            ),
            DashboardSummaryRow.text(
              label: 'Sessions this month',
              value: '${data.mine.sessionsThisMonth}',
            ),
            DashboardSummaryRow.text(
              label: 'Assessments in draft',
              value: '${data.mine.draftAssessments}',
            ),
          ];

    final billingRows = data == null
        ? const <Widget>[]
        : <Widget>[
            DashboardSummaryRow.money(
              label: 'Billed',
              amount: data.money.billed,
              currencySymbol: 'Rs.',
            ),
            DashboardSummaryRow.money(
              label: "Left unpaid on today's bills",
              amount: data.money.duesCreated,
              currencySymbol: 'Rs.',
              emphasis: data.money.duesCreated > 0
                  ? MoneyEmphasis.warning
                  : MoneyEmphasis.normal,
            ),
            DashboardSummaryRow.text(
              label: 'Draft bills',
              value: '${data.money.drafts}',
            ),
          ];

    return DashboardPage(
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: () => _loadDashboard(),
      onRefresh: () => _loadDashboard(showLoader: false),
      bsDateText: data == null || data.todayBs.isEmpty
          ? null
          : '${data.todayBs} BS',
      alertText: firstAlert != null && firstAlert.text.isNotEmpty
          ? firstAlert.text
          : null,
      alertTone: firstAlert != null
          ? _toneFromString(firstAlert.tone)
          : StatusTone.warning,
      onBookTap: widget.onBookTap,
      onNewPatientTap: widget.onNewPatientTap,
      onOpenTodayTap: widget.onOpenTodayTap,
      appointmentsValue: data == null ? null : '${data.today.total}',
      appointmentsSubtext: data == null
          ? null
          : '${data.today.counts.completed} done · $hereNow here now',
      newPatientsValue: data == null ? null : '${data.today.newPatients}',
      collectedAmount: data?.money.collected,
      collectedSubtext: data == null
          ? null
          : (data.money.collected > 0 ? 'Collected' : 'Nothing yet'),
      duesAmount: data?.money.outstanding,
      duesSubtext: data == null
          ? null
          : '${data.money.outstandingBills} ${data.money.outstandingBills == 1 ? 'bill' : 'bills'}',
      upcomingItems: upcomingItems,
      monthTitle: data == null || data.month.label.isEmpty
          ? null
          : '${data.month.label} so far',
      monthSubtitle: data == null || data.month.previousLabel.isEmpty
          ? null
          : 'Compared with ${data.month.previousLabel} up to the same day',
      monthCollectedAmount: data?.month.collected,
      monthVisitsValue: data == null ? null : '${data.month.visits}',
      monthNewPatientsValue: data == null ? null : '${data.month.newPatients}',
      topConditions: data == null
          ? const <MapEntry<String, String>>[]
          : data.month.topConditions
                .map((e) => MapEntry<String, String>(e.name, '${e.count}'))
                .toList(),
      topReferrers: data == null
          ? const <MapEntry<String, String>>[]
          : data.month.topReferrers
                .map((e) => MapEntry<String, String>(e.name, '${e.count}'))
                .toList(),
      visitsPerPhysio: data == null
          ? const <MapEntry<String, String>>[]
          : data.month.physios
                .map((e) => MapEntry<String, String>(e.name, '${e.visits}'))
                .toList(),
      myWorkRows: myWorkRows,
      billingRows: billingRows,
    );
  }
}
