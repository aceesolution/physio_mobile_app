import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/reports_api_service.dart';
import '../data/reports_model.dart';
import '../pages/report_detail_page.dart';
import '../pages/reports_page.dart';

class ReportsHost extends StatefulWidget {
  const ReportsHost({this.apiService, super.key});

  final ReportsApiService? apiService;

  @override
  State<ReportsHost> createState() => _ReportsHostState();
}

class _ReportsHostState extends State<ReportsHost> {
  late final ReportsApiService _apiService;

  ReportsCatalogModel? _catalog;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ReportsApiService();
    _loadCatalog();
  }

  Future<void> _loadCatalog({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final fetched = await _apiService.fetchReportsCatalog();
      if (!mounted) return;
      setState(() {
        _catalog = fetched;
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
        _errorMessage = 'Unable to load reports. Please try again.';
      });
    }
  }

  List<ReportGroupViewModel> _mapGroups() {
    final catalog = _catalog;
    if (catalog == null) return const <ReportGroupViewModel>[];

    return catalog.groups
        .map((group) {
          final groupId = group.name.trim().toLowerCase();
          return ReportGroupViewModel(
            id: groupId,
            title: group.name,
            items: group.reports
                .map(
                  (report) => ReportCatalogItem(
                    id: report.key,
                    title: report.title,
                    subtitle: report.description,
                    groupId: groupId,
                  ),
                )
                .toList(growable: false),
          );
        })
        .toList(growable: false);
  }

  void _openReport(ReportCatalogItem item) {
    final catalog = _catalog;
    ReportDefinitionModel? definition;
    if (catalog != null) {
      for (final group in catalog.groups) {
        final match = group.reports
            .where((r) => r.key == item.id)
            .firstOrNull;
        if (match != null) {
          definition = match;
          break;
        }
      }
    }

    final periods = catalog?.periods ?? const <ReportPeriodOptionModel>[];
    final branches = catalog?.branches ?? const <ReportBranchOptionModel>[];
    final physios = catalog?.physios ?? const <ReportPhysioOptionModel>[];

    final filters = definition?.filters ?? const <String>[];
    final supportsPeriod = filters.isEmpty || filters.contains('period');
    final supportsBranch = filters.contains('branch');
    final supportsPhysio = filters.contains('physio');

    final defaultPeriod =
        periods.where((p) => p.key == 'this_month').firstOrNull ??
        (periods.isNotEmpty ? periods.first : null);

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _ReportDetailRoute(
          apiService: _apiService,
          reportKey: item.id,
          title: item.title,
          description: item.subtitle,
          periods: supportsPeriod ? periods : const <ReportPeriodOptionModel>[],
          branches: supportsBranch
              ? branches
              : const <ReportBranchOptionModel>[],
          physios: supportsPhysio ? physios : const <ReportPhysioOptionModel>[],
          initialPeriodKey: supportsPeriod ? defaultPeriod?.key : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReportsPage(
      groups: _mapGroups(),
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadCatalog,
      onRefresh: () => _loadCatalog(showLoader: false),
      onReportTap: _openReport,
    );
  }
}

class _ReportDetailRoute extends StatefulWidget {
  const _ReportDetailRoute({
    required this.apiService,
    required this.reportKey,
    required this.title,
    required this.description,
    required this.periods,
    required this.branches,
    required this.physios,
    this.initialPeriodKey,
  });

  final ReportsApiService apiService;
  final String reportKey;
  final String title;
  final String description;
  final List<ReportPeriodOptionModel> periods;
  final List<ReportBranchOptionModel> branches;
  final List<ReportPhysioOptionModel> physios;
  final String? initialPeriodKey;

  @override
  State<_ReportDetailRoute> createState() => _ReportDetailRouteState();
}

class _ReportDetailRouteState extends State<_ReportDetailRoute> {
  String? _selectedPeriodKey;
  String _selectedBranchId = '';
  String _selectedPhysioId = '';
  ReportResultModel? _result;
  bool _isLoading = true;
  bool _isExporting = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _selectedPeriodKey = widget.initialPeriodKey;
    _loadReport();
  }

  Future<void> _loadReport({bool showLoader = true}) async {
    final requestId = ++_requestId;
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    final selectedPeriod = widget.periods
        .where((p) => p.key == _selectedPeriodKey)
        .firstOrNull;

    try {
      final fetched = await widget.apiService.fetchReport(
        key: widget.reportKey,
        from: selectedPeriod?.from,
        to: selectedPeriod?.to,
        branch: _selectedBranchId,
        physio: _selectedPhysioId,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _result = fetched;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load report. Please try again.';
      });
    }
  }

  Future<void> _handleExport(String fileType) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    final selectedPeriod = widget.periods
        .where((p) => p.key == _selectedPeriodKey)
        .firstOrNull;

    try {
      final result = await widget.apiService.exportReport(
        key: widget.reportKey,
        file: fileType,
        from: selectedPeriod?.from,
        to: selectedPeriod?.to,
        branch: _selectedBranchId,
        physio: _selectedPhysioId,
      );
      if (!mounted) return;
      if (result.isPreparing) {
        AppSnackbar.info(
          context,
          message:
              'Preparing ${fileType.toUpperCase()} export. Tap again in a moment.',
        );
      } else {
        final kb = (result.bytes.length / 1024).toStringAsFixed(1);
        AppSnackbar.success(
          context,
          message: 'Export ready: ${result.fileName} ($kb KB).',
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to export report.');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  List<ReportRowViewModel> _mapRows(ReportResultModel result) {
    final nameIndex = result.columns.indexWhere((c) => c.key == 'name');
    final codeIndex = result.columns.indexWhere((c) => c.key == 'code');
    final dateIndex = result.columns.indexWhere((c) => c.key == 'date_bs');

    return List<ReportRowViewModel>.generate(result.rows.length, (index) {
      final values = result.rows[index];
      final title = nameIndex >= 0 && nameIndex < values.length
          ? values[nameIndex]
          : (values.firstWhere((v) => v.isNotEmpty, orElse: () => ''));
      final subtitleParts = <String>[
        if (codeIndex >= 0 &&
            codeIndex < values.length &&
            values[codeIndex].isNotEmpty)
          values[codeIndex],
        if (dateIndex >= 0 &&
            dateIndex < values.length &&
            values[dateIndex].isNotEmpty)
          values[dateIndex],
      ];
      return ReportRowViewModel(
        id: 'row_$index',
        title: title,
        subtitle: subtitleParts.join(' · '),
        values: values,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final selectedPeriod = widget.periods
        .where((p) => p.key == _selectedPeriodKey)
        .firstOrNull;

    final periodOptions = widget.periods
        .map((p) => AppDropdownOption<String>(value: p.key, label: p.label))
        .toList(growable: false);
    final branchOptions = widget.branches.isEmpty
        ? const <AppDropdownOption<String>>[]
        : <AppDropdownOption<String>>[
            const AppDropdownOption<String>(value: '', label: 'All branches'),
            ...widget.branches.map(
              (b) => AppDropdownOption<String>(value: b.id, label: b.name),
            ),
          ];
    final physioOptions = widget.physios.isEmpty
        ? const <AppDropdownOption<String>>[]
        : <AppDropdownOption<String>>[
            const AppDropdownOption<String>(
              value: '',
              label: 'All physiotherapists',
            ),
            ...widget.physios.map(
              (p) => AppDropdownOption<String>(value: p.id, label: p.name),
            ),
          ];

    final columns = result == null
        ? const <ReportColumnViewModel>[]
        : result.columns
              .map(
                (c) => ReportColumnViewModel(
                  id: c.key,
                  label: c.label,
                  isNumeric: c.isNumeric,
                ),
              )
              .toList(growable: false);
    final rows = result == null
        ? const <ReportRowViewModel>[]
        : _mapRows(result);
    final totals = result == null
        ? const <ReportTotalItem>[]
        : result.totals
              .map((t) => ReportTotalItem(label: t.label, value: t.value))
              .toList(growable: false);

    final dateRangeText =
        result != null && result.period.bsRangeLabel.isNotEmpty
        ? result.period.bsRangeLabel
        : (selectedPeriod?.bsRangeLabel ?? '');

    return ReportDetailPage(
      title: result?.title.isNotEmpty == true ? result!.title : widget.title,
      description: result?.description.isNotEmpty == true
          ? result!.description
          : widget.description,
      periodOptions: periodOptions,
      selectedPeriodId: _selectedPeriodKey,
      onPeriodChanged: (value) {
        if (value == null || value == _selectedPeriodKey) return;
        _selectedPeriodKey = value;
        _loadReport();
      },
      branchOptions: branchOptions,
      selectedBranchId: _selectedBranchId,
      onBranchChanged: (value) {
        final next = value ?? '';
        if (next == _selectedBranchId) return;
        _selectedBranchId = next;
        _loadReport();
      },
      physioOptions: physioOptions,
      selectedPhysioId: _selectedPhysioId,
      onPhysioChanged: (value) {
        final next = value ?? '';
        if (next == _selectedPhysioId) return;
        _selectedPhysioId = next;
        _loadReport();
      },
      dateRangeText: dateRangeText,
      columns: columns,
      rows: rows,
      totals: totals,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadReport,
      onRefresh: () => _loadReport(showLoader: false),
      onExportExcelTap: _isExporting ? null : () => _handleExport('xlsx'),
      onExportPdfTap: _isExporting ? null : () => _handleExport('pdf'),
    );
  }
}
