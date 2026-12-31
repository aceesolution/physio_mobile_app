import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patient_model.dart';
import '../../patients/data/patients_api_service.dart';
import '../../waitlist/data/appointment_options_model.dart';
import '../data/billing_api_service.dart';
import '../data/billing_model.dart';
import '../pages/billing_page.dart';
import 'bill_detail_host.dart';
import 'new_bill_host.dart';

class BillingHost extends StatefulWidget {
  const BillingHost({
    this.apiService,
    this.patientsApiService,
    super.key,
  });

  final BillingApiService? apiService;
  final PatientsApiService? patientsApiService;

  @override
  State<BillingHost> createState() => _BillingHostState();
}

class _TabCache {
  List<InvoiceSummaryModel> invoices = const <InvoiceSummaryModel>[];
  int totalCount = 0;
  int currentPage = 1;
  bool hasMore = false;
  bool hasLoaded = false;
  bool isLoading = false;
  bool isLoadingMore = false;
  String? errorMessage;
  String loadedQuery = '';
  int requestToken = 0;
}

class _BillingHostState extends State<BillingHost> {
  late final BillingApiService _apiService;
  late final PatientsApiService _patientsApiService;
  final TextEditingController _searchController = TextEditingController();

  AppointmentOptionsModel? _options;
  BillingTab _selectedTab = BillingTab.today;
  String _searchQuery = '';

  final Map<BillingTab, _TabCache> _tabCaches = <BillingTab, _TabCache>{
    BillingTab.today: _TabCache(),
    BillingTab.dues: _TabCache(),
    BillingTab.drafts: _TabCache(),
    BillingTab.all: _TabCache(),
  };

  List<PatientPackageModel> _packages = const <PatientPackageModel>[];
  bool _packagesLoaded = false;
  bool _packagesLoading = false;
  String? _packagesError;
  int _packagesRequestToken = 0;

  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? BillingApiService();
    _patientsApiService = widget.patientsApiService ?? PatientsApiService();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _todayAd {
    final fromOptions = _options?.today.trim() ?? '';
    if (fromOptions.isNotEmpty) return fromOptions;
    return NepaliDateHelper.formatAdIso(DateTime.now());
  }

  _TabCache _cacheFor(BillingTab tab) => _tabCaches[tab]!;

  Future<void> _loadInitial() async {
    _cacheFor(_selectedTab).isLoading = true;
    try {
      final options = await _apiService.fetchAppointmentOptions();
      if (!mounted) return;
      _options = options;
    } catch (_) {
      // Fallback to device date for Today filter if options are unavailable.
    }
    if (!mounted) return;
    await _loadTab(_selectedTab, reset: true);
  }

  Future<void> _loadTab(
    BillingTab tab, {
    required bool reset,
    bool background = false,
  }) async {
    if (tab == BillingTab.packages) {
      await _loadPackages(background: background);
      return;
    }
    await _loadInvoices(tab, reset: reset, background: background);
  }

  Future<void> _loadInvoices(
    BillingTab tab, {
    required bool reset,
    bool background = false,
  }) async {
    final cache = _cacheFor(tab);
    final token = ++cache.requestToken;
    final nextPage = reset ? 1 : cache.currentPage + 1;
    final query = _searchQuery;

    if (reset) {
      if (mounted) {
        setState(() {
          if (background && cache.hasLoaded) {
            _isRefreshing = true;
          } else {
            cache.isLoading = true;
          }
          cache.isLoadingMore = false;
          cache.errorMessage = null;
        });
      }
    } else {
      if (cache.isLoadingMore || !cache.hasMore) return;
      if (mounted) {
        setState(() => cache.isLoadingMore = true);
      }
    }

    String? from;
    String? to;
    String? payment;
    String? status;

    switch (tab) {
      case BillingTab.today:
        from = _todayAd;
        to = _todayAd;
      case BillingTab.dues:
        payment = 'due';
      case BillingTab.drafts:
        status = 'draft';
      case BillingTab.all:
        break;
      case BillingTab.packages:
        break;
    }

    try {
      final fetched = await _apiService.fetchInvoices(
        page: nextPage,
        from: from,
        to: to,
        payment: payment,
        status: status,
        q: query,
      );
      if (!mounted || token != cache.requestToken) return;

      setState(() {
        cache.invoices = reset
            ? fetched.results
            : <InvoiceSummaryModel>[...cache.invoices, ...fetched.results];
        cache.totalCount = fetched.count;
        cache.currentPage = nextPage;
        cache.hasMore = fetched.hasNext;
        cache.hasLoaded = true;
        cache.loadedQuery = query;
        cache.isLoading = false;
        cache.isLoadingMore = false;
        cache.errorMessage = null;
        _isRefreshing = false;
      });
    } on ApiException catch (error) {
      if (!mounted || token != cache.requestToken) return;
      if (reset) {
        setState(() {
          cache.isLoading = false;
          cache.isLoadingMore = false;
          _isRefreshing = false;
          if (!background || !cache.hasLoaded) {
            cache.errorMessage = error.message;
          }
        });
      } else {
        setState(() => cache.isLoadingMore = false);
        AppSnackbar.error(context, message: error.message);
      }
    } catch (_) {
      if (!mounted || token != cache.requestToken) return;
      if (reset) {
        setState(() {
          cache.isLoading = false;
          cache.isLoadingMore = false;
          _isRefreshing = false;
          if (!background || !cache.hasLoaded) {
            cache.errorMessage = 'Unable to load bills. Please try again.';
          }
        });
      } else {
        setState(() => cache.isLoadingMore = false);
        AppSnackbar.error(context, message: 'Unable to load more bills.');
      }
    }
  }

  Future<void> _loadPackages({bool background = false}) async {
    final token = ++_packagesRequestToken;
    if (mounted) {
      setState(() {
        if (background && _packagesLoaded) {
          _isRefreshing = true;
        } else {
          _packagesLoading = true;
        }
        _packagesError = null;
      });
    }

    try {
      final fetched = await _apiService.fetchPatientPackages(state: 'active');
      if (!mounted || token != _packagesRequestToken) return;
      setState(() {
        _packages = fetched;
        _packagesLoaded = true;
        _packagesLoading = false;
        _packagesError = null;
        _isRefreshing = false;
      });
    } on ApiException catch (error) {
      if (!mounted || token != _packagesRequestToken) return;
      setState(() {
        _packagesLoading = false;
        _isRefreshing = false;
        if (!background || !_packagesLoaded) {
          _packagesError = error.message;
        }
      });
    } catch (_) {
      if (!mounted || token != _packagesRequestToken) return;
      setState(() {
        _packagesLoading = false;
        _isRefreshing = false;
        if (!background || !_packagesLoaded) {
          _packagesError = 'Unable to load packages. Please try again.';
        }
      });
    }
  }

  void _handleTabChanged(BillingTab tab) {
    if (tab == _selectedTab) return;
    setState(() => _selectedTab = tab);
    if (tab == BillingTab.packages) {
      _loadPackages(background: _packagesLoaded);
      return;
    }
    final cache = _cacheFor(tab);
    final staleQuery = cache.loadedQuery != _searchQuery;
    _loadInvoices(
      tab,
      reset: true,
      background: cache.hasLoaded && !staleQuery,
    );
  }

  void _handleSearchChanged(String value) {
    final effective = _searchController.text.trim();
    if (value.trim() != effective) return;
    if (effective == _searchQuery) return;
    setState(() => _searchQuery = effective);
    if (_selectedTab != BillingTab.packages) {
      _loadInvoices(_selectedTab, reset: true);
    }
  }

  void _handleSearchSubmitted(String value) {
    final trimmed = value.trim();
    if (trimmed == _searchQuery) return;
    setState(() => _searchQuery = trimmed);
    if (_selectedTab != BillingTab.packages) {
      _loadInvoices(_selectedTab, reset: true);
    }
  }

  String _formatInvoiceDateBs(InvoiceSummaryModel invoice) {
    final source = invoice.issuedOn ?? invoice.createdAt;
    final bs = NepaliDateHelper.formatAdStringAsBsIso(source);
    return bs != null && bs.isNotEmpty ? '$bs BS' : '';
  }

  String _formatPackageValidTillBs(PatientPackageModel pkg) {
    if (pkg.expiresBs.isNotEmpty) return '${pkg.expiresBs} BS';
    final bs = NepaliDateHelper.formatAdStringAsBsIso(pkg.expiresOn);
    return bs != null && bs.isNotEmpty ? '$bs BS' : '';
  }

  List<BillingBillItem> _mapBillsForTab(BillingTab tab) {
    if (tab == BillingTab.packages) return const <BillingBillItem>[];
    return _cacheFor(tab).invoices
        .map(
          (inv) => BillingBillItem(
            id: inv.id,
            billNumber: inv.displayNumber,
            dateText: _formatInvoiceDateBs(inv),
            patientName: inv.patientName,
            patientCode: inv.patientCode,
            totalText: Money.format(inv.totalAmount),
            dueText: inv.hasDue ? Money.format(inv.dueAmount) : '—',
            hasDue: inv.hasDue,
            statusLabel: inv.displayStatusLabel,
            statusTone: inv.displayStatusTone,
          ),
        )
        .toList(growable: false);
  }

  List<BillingPackageItem> _mapPackages() {
    final needle = _searchQuery.toLowerCase();
    final filtered = needle.isEmpty
        ? _packages
        : _packages
              .where(
                (p) =>
                    p.patientName.toLowerCase().contains(needle) ||
                    p.patientCode.toLowerCase().contains(needle) ||
                    p.name.toLowerCase().contains(needle) ||
                    p.invoiceNumber.toLowerCase().contains(needle),
              )
              .toList(growable: false);

    return filtered
        .map(
          (pkg) => BillingPackageItem(
            id: pkg.id,
            patientName: pkg.patientName,
            patientCode: pkg.patientCode,
            packageName: pkg.name,
            leftText: pkg.leftText,
            validTillText: _formatPackageValidTillBs(pkg),
            progress: pkg.sessions > 0
                ? (pkg.remaining / pkg.sessions).clamp(0.0, 1.0)
                : null,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _openNewBill() async {
    final created = await AppBottomSheet.show<InvoiceDetailModel>(
      context,
      title: 'New bill',
      showCloseButton: true,
      builder: (_) => _StartNewBillSheet(
        apiService: _apiService,
        patientsApiService: _patientsApiService,
      ),
    );
    if (created == null || !mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NewBillHost(
          invoiceId: created.id,
          initialDraft: created,
          apiService: _apiService,
        ),
      ),
    );
    if (!mounted) return;
    await _loadTab(_selectedTab, reset: true, background: true);
  }

  Future<void> _openBill(BillingBillItem bill) async {
    final activeInvoices = _selectedTab == BillingTab.packages
        ? const <InvoiceSummaryModel>[]
        : _cacheFor(_selectedTab).invoices;
    final match = activeInvoices.where((i) => i.id == bill.id).firstOrNull;
    final isDraft = match?.status.toLowerCase() == 'draft';

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => isDraft
            ? NewBillHost(invoiceId: bill.id, apiService: _apiService)
            : BillDetailHost(invoiceId: bill.id, apiService: _apiService),
      ),
    );
    if (!mounted) return;
    await _loadTab(_selectedTab, reset: true, background: true);
  }

  @override
  Widget build(BuildContext context) {
    final isPackages = _selectedTab == BillingTab.packages;
    final activeCache = isPackages ? null : _cacheFor(_selectedTab);
    final activeInvoices = activeCache?.invoices ?? const <InvoiceSummaryModel>[];
    final totalBilled = activeInvoices.fold<double>(
      0,
      (sum, inv) => sum + inv.totalAmount,
    );
    final totalDue = activeInvoices.fold<double>(
      0,
      (sum, inv) => sum + inv.dueAmount,
    );
    final billCount = (activeCache?.totalCount ?? 0) > 0
        ? activeCache!.totalCount
        : activeInvoices.length;
    final activeError = isPackages ? _packagesError : activeCache?.errorMessage;
    final filteredPackages = _mapPackages();
    final totalRemainingSessions = _packages.fold<int>(
      0,
      (sum, pkg) => sum + pkg.remaining,
    );

    final showBillKpis = !isPackages &&
        (activeCache?.hasLoaded ?? false) &&
        activeError == null;
    final showPackageKpis = isPackages && _packagesLoaded && activeError == null;

    return BillingPage(
      kpiBilledText: showBillKpis
          ? Money.format(totalBilled)
          : (showPackageKpis ? '${filteredPackages.length}' : null),
      kpiDueText: showBillKpis
          ? Money.format(totalDue)
          : (showPackageKpis ? '$totalRemainingSessions' : null),
      kpiBillCount: showBillKpis ? billCount : null,
      kpiHasDue: !isPackages && totalDue > 0.004,
      selectedTab: _selectedTab,
      onTabChanged: _handleTabChanged,
      searchController: _searchController,
      onSearchChanged: _handleSearchChanged,
      onSearchSubmitted: _handleSearchSubmitted,
      onNewBillTap: _openNewBill,
      onBillTap: _openBill,
      packages: filteredPackages,
      billsForTab: _mapBillsForTab,
      isLoadingForTab: (tab) => tab == BillingTab.packages
          ? (_packagesLoading && !_packagesLoaded)
          : (_cacheFor(tab).isLoading && !_cacheFor(tab).hasLoaded),
      errorForTab: (tab) => tab == BillingTab.packages
          ? _packagesError
          : _cacheFor(tab).errorMessage,
      hasMoreForTab: (tab) =>
          tab != BillingTab.packages && _cacheFor(tab).hasMore,
      isLoadingMoreForTab: (tab) =>
          tab != BillingTab.packages && _cacheFor(tab).isLoadingMore,
      onLoadMoreForTab: (tab) => _loadInvoices(tab, reset: false),
      isRefreshing: _isRefreshing,
      onRetry: () => _loadTab(_selectedTab, reset: true),
      onRefresh: () => _loadTab(_selectedTab, reset: true, background: true),
    );
  }
}

class _StartNewBillSheet extends StatefulWidget {
  const _StartNewBillSheet({
    required this.apiService,
    required this.patientsApiService,
  });

  final BillingApiService apiService;
  final PatientsApiService patientsApiService;

  @override
  State<_StartNewBillSheet> createState() => _StartNewBillSheetState();
}

class _StartNewBillSheetState extends State<_StartNewBillSheet> {
  List<PatientModel> _patients = const <PatientModel>[];
  bool _loadingPatients = true;
  String? _patientsError;

  String? _selectedPatientId;
  PatientBillingSummaryModel? _summary;
  bool _loadingSummary = false;
  String? _summaryError;

  bool _creating = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() {
      _loadingPatients = true;
      _patientsError = null;
    });
    try {
      final res = await widget.patientsApiService.fetchPatients();
      if (!mounted) return;
      setState(() {
        _patients = res.results;
        _loadingPatients = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingPatients = false;
        _patientsError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingPatients = false;
        _patientsError = 'Unable to load patients.';
      });
    }
  }

  Future<void> _onPatientSelected(String? patientId) async {
    final id = patientId?.trim() ?? '';
    if (id.isEmpty) return;
    setState(() {
      _selectedPatientId = id;
      _summary = null;
      _summaryError = null;
      _submitError = null;
      _loadingSummary = true;
    });
    try {
      final summary = await widget.apiService.fetchPatientBilling(id);
      if (!mounted || _selectedPatientId != id) return;
      setState(() {
        _summary = summary;
        _loadingSummary = false;
      });
    } on ApiException catch (e) {
      if (!mounted || _selectedPatientId != id) return;
      setState(() {
        _loadingSummary = false;
        _summaryError = e.message;
      });
    } catch (_) {
      if (!mounted || _selectedPatientId != id) return;
      setState(() {
        _loadingSummary = false;
        _summaryError = 'Could not load patient billing summary.';
      });
    }
  }

  Future<void> _createDraft() async {
    final patientId = _selectedPatientId;
    if (patientId == null || patientId.isEmpty) {
      setState(() => _submitError = 'Please select a patient first.');
      return;
    }
    setState(() {
      _creating = true;
      _submitError = null;
    });
    try {
      final created = await widget.apiService.createInvoice(
        patientId: patientId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _submitError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _submitError = 'Unable to create draft bill.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final patientOptions = _patients
        .map(
          (p) => AppPickerOption<String>(
            value: p.id,
            label: p.fullName,
            subtitle: <String>[
              if (p.patientCode.isNotEmpty) p.patientCode,
              if (p.phone.isNotEmpty) p.phone,
            ].join(' · '),
          ),
        )
        .toList(growable: false);

    final selectedPatient = _selectedPatientId == null
        ? null
        : _patients.where((p) => p.id == _selectedPatientId).firstOrNull;
    final summary = _summary;
    final dueValue = double.tryParse(summary?.due ?? '0') ?? 0;
    final advanceValue = double.tryParse(summary?.advance ?? '0') ?? 0;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_loadingPatients)
            const SkeletonBox(width: double.infinity, height: 52)
          else if (_patientsError != null)
            ErrorView(
              title: 'Could not load patients',
              message: _patientsError!,
              retryLabel: 'Retry',
              onRetry: _loadPatients,
            )
          else
            AppSelectSheetField<String>(
              label: 'Patient',
              isRequired: true,
              enabled: !_creating && patientOptions.isNotEmpty,
              value: _selectedPatientId,
              hintText: 'Search patient name, code or phone',
              sheetTitle: 'Select patient',
              searchHint: 'Search patient name, code or phone',
              emptySearchMessage: 'No matching patients',
              leadingIcon: Icon(
                Icons.person_outline_rounded,
                size: 18,
                color: colors.textSecondary,
              ),
              options: patientOptions,
              onChanged: _onPatientSelected,
            ),
          if (selectedPatient != null) ...<Widget>[
            const AppGap.s12(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      AppAvatar(
                        name: selectedPatient.fullName,
                        size: AppAvatarSize.sm,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              selectedPatient.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  (textTheme.titleSmall ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                            Text(
                              <String>[
                                if (selectedPatient.patientCode.isNotEmpty)
                                  selectedPatient.patientCode,
                                if (selectedPatient.phone.isNotEmpty)
                                  selectedPatient.phone,
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.labelSmall ?? const TextStyle())
                                  .copyWith(color: colors.textSubtle),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_loadingSummary) ...<Widget>[
                    const AppGap.s12(),
                    const SkeletonBox(width: double.infinity, height: 32),
                  ] else if (_summaryError != null) ...<Widget>[
                    const AppGap.s8(),
                    Text(
                      _summaryError!,
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .copyWith(color: colors.textSecondary),
                    ),
                  ] else if (summary != null) ...<Widget>[
                    const AppGap.s12(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        if (summary.priceCategoryName.isNotEmpty)
                          StatusBadge(
                            label: summary.priceCategoryName,
                            tone: StatusTone.neutral,
                          ),
                        StatusBadge(
                          label: dueValue > 0.004
                              ? 'Due ${Money.format(dueValue)}'
                              : 'No dues',
                          tone: dueValue > 0.004
                              ? StatusTone.danger
                              : StatusTone.success,
                        ),
                        if (advanceValue > 0.004)
                          StatusBadge(
                            label: 'Advance ${Money.format(advanceValue)}',
                            tone: StatusTone.info,
                          ),
                        if (summary.packages.isNotEmpty)
                          StatusBadge(
                            label:
                                '${summary.packages.length} active package${summary.packages.length == 1 ? '' : 's'}',
                            tone: StatusTone.info,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (_submitError != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _submitError!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          const AppGap.s16(),
          AppButton(
            label: _creating ? 'Creating draft...' : 'Start draft bill',
            isFullWidth: true,
            onPressed: _creating || _selectedPatientId == null
                ? null
                : _createDraft,
          ),
        ],
      ),
    );
  }
}
