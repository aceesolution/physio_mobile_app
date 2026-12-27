import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_model.dart';
import '../data/patients_api_service.dart';
import '../pages/patients_page.dart';
import 'patient_list_card.dart';

class PatientsTab extends StatefulWidget {
  const PatientsTab({
    this.apiService,
    this.onProfileTap,
    this.onPatientTap,
    super.key,
  });

  final PatientsApiService? apiService;
  final VoidCallback? onProfileTap;
  final ValueChanged<PatientModel>? onPatientTap;

  @override
  State<PatientsTab> createState() => _PatientsTabState();
}

class _PatientsTabState extends State<PatientsTab> {
  late final PatientsApiService _apiService;
  final List<PatientModel> _patients = <PatientModel>[];
  int _totalCount = 0;
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String _selectedFilterId = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PatientsApiService();
    _loadFirstPage();
  }

  Future<void> _loadFirstPage({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final response = await _apiService.fetchPatients(page: 1);
      if (!mounted) return;
      setState(() {
        _patients
          ..clear()
          ..addAll(response.results);
        _totalCount = response.count;
        _currentPage = 1;
        _hasNextPage = response.next != null && response.next!.isNotEmpty;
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
        _errorMessage = 'Unable to load patients. Please try again.';
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasNextPage) return;
    setState(() => _isLoadingMore = true);

    try {
      final nextPage = _currentPage + 1;
      final response = await _apiService.fetchPatients(page: nextPage);
      if (!mounted) return;
      setState(() {
        _patients.addAll(response.results);
        _totalCount = response.count;
        _currentPage = nextPage;
        _hasNextPage = response.next != null && response.next!.isNotEmpty;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  List<AppChipOption<String>> _buildFilterOptions() {
    if (_patients.isEmpty) return const <AppChipOption<String>>[];
    final tags = <String>{};
    for (final patient in _patients) {
      tags.addAll(patient.tags);
    }
    return <AppChipOption<String>>[
      AppChipOption<String>(value: 'all', label: 'All $_totalCount'),
      ...tags.map(
        (tag) => AppChipOption<String>(
          value: tag.toLowerCase(),
          label: tag[0].toUpperCase() + tag.substring(1),
        ),
      ),
    ];
  }

  List<PatientModel> _filteredPatients() {
    final query = _searchQuery.trim().toLowerCase();
    return _patients.where((patient) {
      final matchesTag =
          _selectedFilterId == 'all' ||
          patient.tags.any((tag) => tag.toLowerCase() == _selectedFilterId);
      if (!matchesTag) return false;
      if (query.isEmpty) return true;
      return patient.fullName.toLowerCase().contains(query) ||
          patient.patientCode.toLowerCase().contains(query) ||
          patient.phone.toLowerCase().contains(query) ||
          patient.district.toLowerCase().contains(query) ||
          patient.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  Widget _buildPatientCard(PatientModel patient) {
    final hasTags = patient.tags.isNotEmpty;
    final hasPhysio = patient.assignedPhysioName.isNotEmpty;
    final statusLabel = hasTags
        ? patient.tags.first
        : (hasPhysio ? patient.assignedPhysioName : 'Registered');
    final statusTone = hasTags
        ? StatusTone.info
        : (hasPhysio ? StatusTone.success : StatusTone.neutral);
    final statusIcon = hasTags
        ? Icons.local_offer_outlined
        : (hasPhysio
              ? Icons.person_outline_rounded
              : Icons.how_to_reg_outlined);

    final detailsParts = <String>[
      if (patient.district.isNotEmpty) patient.district,
      if (patient.phone.isNotEmpty) patient.phone,
    ];
    final dateLabel = patient.registeredBs.isNotEmpty
        ? patient.registeredBs
        : patient.registeredOn;

    return PatientListCard(
      name: patient.fullName,
      patientCode: patient.patientCode,
      ageGenderLabel: patient.ageGenderLabel,
      statusLabel: statusLabel,
      statusTone: statusTone,
      statusIcon: statusIcon,
      conditionLabel: detailsParts.join(' · '),
      progressLabel: dateLabel,
      onTap: widget.onPatientTap != null
          ? () => widget.onPatientTap!(patient)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPatients();
    final filterOptions = _buildFilterOptions();
    final hasFilters =
        _selectedFilterId != 'all' || _searchQuery.trim().isNotEmpty;

    return PatientsPage(
      onProfileTap: widget.onProfileTap,
      isLoading: _isLoading,
      isLoadingMore: _isLoadingMore,
      errorMessage: _errorMessage,
      onRetry: () => _loadFirstPage(),
      onRefresh: () => _loadFirstPage(showLoader: false),
      onLoadMore: _hasNextPage ? _loadNextPage : null,
      filterOptions: filterOptions,
      selectedFilterId: _selectedFilterId,
      onFilterChanged: (id) => setState(() => _selectedFilterId = id),
      patientCards: filtered.map(_buildPatientCard).toList(),
      onSearchChanged: (query) => setState(() => _searchQuery = query),
      onSearchSubmitted: (query) => setState(() => _searchQuery = query),
      onClearSearch: () => setState(() => _searchQuery = ''),
      emptyActionLabel: hasFilters ? 'Reset filters' : null,
      onEmptyAction: hasFilters
          ? () => setState(() {
              _selectedFilterId = 'all';
              _searchQuery = '';
            })
          : null,
    );
  }
}
