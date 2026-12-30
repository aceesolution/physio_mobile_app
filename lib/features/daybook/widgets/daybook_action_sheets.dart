import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patient_model.dart';
import '../../patients/data/patients_api_service.dart';
import '../data/daybook_api_service.dart';
import '../data/daybook_model.dart';

class DayBookRecordVisitSheet extends StatefulWidget {
  const DayBookRecordVisitSheet({
    required this.apiService,
    required this.physios,
    this.branchId,
    this.patientsApiService,
    super.key,
  });

  final DayBookApiService apiService;
  final List<DayBookPhysioOptionModel> physios;
  final String? branchId;
  final PatientsApiService? patientsApiService;

  static Future<DayBookRecordVisitResultModel?> show(
    BuildContext context, {
    required DayBookApiService apiService,
    required List<DayBookPhysioOptionModel> physios,
    String? branchId,
    PatientsApiService? patientsApiService,
  }) {
    return AppBottomSheet.show<DayBookRecordVisitResultModel>(
      context,
      title: 'Patient came for a session',
      showCloseButton: true,
      builder: (_) => DayBookRecordVisitSheet(
        apiService: apiService,
        physios: physios,
        branchId: branchId,
        patientsApiService: patientsApiService,
      ),
    );
  }

  @override
  State<DayBookRecordVisitSheet> createState() =>
      _DayBookRecordVisitSheetState();
}

class _DayBookRecordVisitSheetState extends State<DayBookRecordVisitSheet> {
  late final PatientsApiService _patientsApi;

  List<PatientModel> _patients = const <PatientModel>[];
  bool _loadingPatients = true;
  String? _patientsError;

  String? _selectedPatientId;
  DayBookVisitCheckModel? _visitCheck;
  bool _loadingCheck = false;
  String? _checkError;

  String _selectedPackageId = '';
  String _selectedPhysioId = '';
  bool _recordAgain = false;

  bool _submitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _patientsApi = widget.patientsApiService ?? PatientsApiService();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() {
      _loadingPatients = true;
      _patientsError = null;
    });
    try {
      final response = await _patientsApi.fetchPatients();
      if (!mounted) return;
      setState(() {
        _patients = response.results;
        _loadingPatients = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingPatients = false;
        _patientsError = error.message;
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
    final trimmed = patientId?.trim() ?? '';
    if (trimmed.isEmpty) return;
    setState(() {
      _selectedPatientId = trimmed;
      _visitCheck = null;
      _checkError = null;
      _submitError = null;
      _selectedPackageId = '';
      _recordAgain = false;
      _loadingCheck = true;
    });

    try {
      final result = await widget.apiService.fetchVisitCheck(
        patientId: trimmed,
      );
      if (!mounted) return;
      final defaultPkg = result.defaultPackage ?? '';
      final hasDefault = result.packages.any((p) => p.id == defaultPkg);
      setState(() {
        _visitCheck = result;
        _selectedPackageId = hasDefault ? defaultPkg : '';
        _loadingCheck = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingCheck = false;
        _checkError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingCheck = false;
        _checkError = 'Could not check patient status for today.';
      });
    }
  }

  Future<void> _submit() async {
    final patientId = _selectedPatientId;
    if (patientId == null || patientId.isEmpty) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    try {
      final result = await widget.apiService.recordVisit(
        patientId: patientId,
        branchId: widget.branchId,
        physioId: _selectedPhysioId.isEmpty ? null : _selectedPhysioId,
        packageId: _selectedPackageId.isEmpty ? null : _selectedPackageId,
        again: _recordAgain,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = 'Unable to record visit. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final check = _visitCheck;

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

    final packageOptions = <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'No package'),
      if (check != null)
        ...check.packages.map(
          (pkg) => AppDropdownOption<String>(
            value: pkg.id,
            label: '${pkg.name} (${pkg.left}/${pkg.sessions} left)',
          ),
        ),
    ];

    final physioOptions = <AppDropdownOption<String>>[
      const AppDropdownOption<String>(value: '', label: 'Not set'),
      ...widget.physios.map(
        (p) => AppDropdownOption<String>(value: p.id, label: p.name),
      ),
    ];

    final selectedPatient = _selectedPatientId == null
        ? null
        : _patients.where((p) => p.id == _selectedPatientId).firstOrNull;
    final selectedName = (check?.patientName.isNotEmpty == true)
        ? check!.patientName
        : (selectedPatient?.fullName ?? '');
    final selectedCode = (check?.patientCode.isNotEmpty == true)
        ? check!.patientCode
        : (selectedPatient?.patientCode ?? '');
    final selectedPhone = selectedPatient?.phone ?? '';
    final selectedMeta = <String>[
      if (selectedCode.isNotEmpty) selectedCode,
      if (selectedPhone.isNotEmpty) selectedPhone,
    ].join(' · ');

    final hasPackages = check != null && check.packages.isNotEmpty;
    final needsAgain = check != null && check.recorded.isNotEmpty;
    final canSubmit =
        _selectedPatientId != null &&
        !_loadingCheck &&
        !_submitting &&
        (!needsAgain || _recordAgain);

    final bookingMessage = check == null
        ? ''
        : (check.booked != null
              ? "Today's booking: ${<String>[
                  if (check.booked!.time.isNotEmpty) check.booked!.time,
                  if (check.booked!.kind.isNotEmpty) check.booked!.kind,
                  if (check.booked!.physio.isNotEmpty) check.booked!.physio,
                ].join(' · ')}${check.booked!.status.isNotEmpty ? ' (${check.booked!.status.replaceAll('_', ' ')})' : ''}."
              : 'No booking today: the visit is recorded now.');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            "Find the patient by name, Patient ID or phone. Today's visit is recorded and, with a package, one session is used.",
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const AppGap.s16(),
          if (_selectedPatientId != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s12,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          selectedName.isNotEmpty
                              ? selectedName
                              : 'Selected patient',
                          style: (textTheme.bodyMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (selectedMeta.isNotEmpty)
                          Text(
                            selectedMeta,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(color: colors.textSecondary),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => setState(() {
                            _selectedPatientId = null;
                            _visitCheck = null;
                            _checkError = null;
                            _submitError = null;
                            _selectedPackageId = '';
                            _recordAgain = false;
                          }),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.textSecondary,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Change'),
                  ),
                ],
              ),
            )
          else if (_loadingPatients)
            const SkeletonBox(width: double.infinity, height: 52)
          else if (_patientsError != null)
            ErrorView(
              title: 'Patients unavailable',
              message: _patientsError!,
              retryLabel: 'Retry',
              onRetry: _loadPatients,
            )
          else
            AppSelectSheetField<String>(
              label: 'Patient',
              hintText: 'Find by name, Patient ID or phone',
              sheetTitle: 'Select patient',
              searchHint: 'Search by name, ID or phone',
              isRequired: true,
              value: _selectedPatientId,
              options: patientOptions,
              onChanged: _onPatientSelected,
            ),
          if (_loadingCheck) ...<Widget>[
            const AppGap.s16(),
            const SkeletonBox(width: double.infinity, height: 16),
            const AppGap.s8(),
            const SkeletonBox(width: double.infinity, height: 16),
          ] else if (_checkError != null) ...<Widget>[
            const AppGap.s16(),
            Text(
              _checkError!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ] else if (check != null) ...<Widget>[
            const AppGap.s16(),
            Text(
              bookingMessage,
              style: AppTextStyles.tabular(
                (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: check.booked != null
                      ? colors.textPrimary
                      : colors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const AppGap.s8(),
            if (!hasPackages)
              Text(
                'No package with sessions left. The visit is recorded; bill it as usual.',
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              )
            else ...<Widget>[
              const AppGap.s4(),
              AppDropdownField<String>(
                label: 'Package',
                value: _selectedPackageId,
                options: packageOptions,
                onChanged: (value) =>
                    setState(() => _selectedPackageId = value ?? ''),
              ),
            ],
            if (needsAgain) ...<Widget>[
              const AppGap.s12(),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _recordAgain = !_recordAgain),
                child: Row(
                  children: <Widget>[
                    Checkbox(
                      value: _recordAgain,
                      onChanged: (value) =>
                          setState(() => _recordAgain = value ?? false),
                    ),
                    Expanded(
                      child: Text(
                        '${check.recorded.length} visit(s) already recorded today. Record another visit.',
                        style: (textTheme.bodySmall ?? const TextStyle())
                            .copyWith(color: colors.warning.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (widget.physios.isNotEmpty) ...<Widget>[
              const AppGap.s16(),
              AppDropdownField<String>(
                label: 'Physiotherapist',
                value: _selectedPhysioId,
                options: physioOptions,
                onChanged: (value) =>
                    setState(() => _selectedPhysioId = value ?? ''),
              ),
            ],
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
          const AppGap.s20(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 250 || textScale > 1.25;
              final cancelBtn = AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                isFullWidth: stack,
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context).pop(),
              );
              final submitBtn = AppButton(
                label: _submitting ? 'Recording...' : 'Record visit',
                isFullWidth: stack,
                onPressed: canSubmit ? _submit : null,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    submitBtn,
                    const AppGap.s8(),
                    cancelBtn,
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  cancelBtn,
                  const SizedBox(width: AppSpacing.s12),
                  submitBtn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class DayBookCloseDaySheet extends StatefulWidget {
  const DayBookCloseDaySheet({
    required this.apiService,
    required this.closingSummary,
    required this.date,
    this.dateBs = '',
    super.key,
  });

  final DayBookApiService apiService;
  final DayBookClosingSummaryModel closingSummary;
  final String date;
  final String dateBs;

  static Future<DayBookClosingRecordModel?> show(
    BuildContext context, {
    required DayBookApiService apiService,
    required DayBookClosingSummaryModel closingSummary,
    required String date,
    String dateBs = '',
  }) {
    return AppBottomSheet.show<DayBookClosingRecordModel>(
      context,
      title: 'Close day',
      showCloseButton: true,
      builder: (_) => DayBookCloseDaySheet(
        apiService: apiService,
        closingSummary: closingSummary,
        date: date,
        dateBs: dateBs,
      ),
    );
  }

  @override
  State<DayBookCloseDaySheet> createState() => _DayBookCloseDaySheetState();
}

class _DayBookCloseDaySheetState extends State<DayBookCloseDaySheet> {
  static const List<int> _kNotes = <int>[1000, 500, 100, 50, 20, 10, 5];

  final Map<int, TextEditingController> _noteControllers =
      <int, TextEditingController>{};
  final TextEditingController _countedController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    for (final value in _kNotes) {
      _noteControllers[value] = TextEditingController();
    }
    _countedController.text = widget.closingSummary.expectedCash
        .toStringAsFixed(2);
  }

  @override
  void dispose() {
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    _countedController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Map<String, int> _collectDenominations() {
    final map = <String, int>{};
    for (final value in _kNotes) {
      final count = int.tryParse(_noteControllers[value]?.text.trim() ?? '');
      if (count != null && count > 0) {
        map['$value'] = count;
      }
    }
    return map;
  }

  void _recalculateFromDenominations() {
    var total = 0;
    for (final value in _kNotes) {
      final count = int.tryParse(_noteControllers[value]?.text.trim() ?? '');
      if (count != null && count > 0) {
        total += value * count;
      }
    }
    setState(() {
      _countedController.text = total.toStringAsFixed(2);
      _errorMessage = null;
    });
  }

  num _parsedCountedCash() {
    return num.tryParse(_countedController.text.trim()) ?? 0;
  }

  Future<void> _submit() async {
    final rawCounted = _countedController.text.trim();
    final counted = num.tryParse(rawCounted);
    if (counted == null || counted < 0) {
      setState(() => _errorMessage = 'Enter a valid counted cash amount.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final denominations = _collectDenominations();
      final result = await widget.apiService.closeDay(
        branchId: widget.closingSummary.branch,
        date: widget.date,
        denominations: denominations.isEmpty ? null : denominations,
        countedCash: counted,
        note: _noteController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = 'Unable to close day. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final summary = widget.closingSummary;
    final counted = _parsedCountedCash();
    final diff = counted - summary.expectedCash;
    final diffColor = diff == 0
        ? colors.success.text
        : (diff < 0 ? colors.danger.text : colors.warning.text);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  <String>[
                    if (summary.branchName.isNotEmpty) summary.branchName,
                    if (widget.dateBs.isNotEmpty)
                      widget.dateBs
                    else
                      widget.date,
                  ].join(' · '),
                  style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppGap.s8(),
                _SheetSummaryRow(
                  label: 'Expected cash',
                  amount: summary.expectedCash,
                ),
                const SizedBox(height: 4),
                _SheetSummaryRow(
                  label: 'Cash expenses',
                  amount: summary.cashExpenses,
                ),
                const AppGap.s8(),
                const AppDivider(),
                const AppGap.s8(),
                _SheetSummaryRow(
                  label: 'Difference',
                  amount: diff,
                  valueColor: diffColor,
                  emphasized: true,
                ),
              ],
            ),
          ),
          const AppGap.s16(),
          Text(
            'DENOMINATIONS (OPTIONAL)',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s8(),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: _kNotes.map((value) {
              return SizedBox(
                width: 96,
                child: AppTextField(
                  controller: _noteControllers[value],
                  label: 'Rs. $value',
                  hintText: '0',
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (_) => _recalculateFromDenominations(),
                ),
              );
            }).toList(growable: false),
          ),
          const AppGap.s16(),
          AppTextField(
            controller: _countedController,
            label: 'Counted cash',
            hintText: '0.00',
            isRequired: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _errorMessage = null),
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _noteController,
            label: 'Note',
            hintText: 'Optional closing note',
            maxLines: 2,
            minLines: 2,
          ),
          if (_errorMessage != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _errorMessage!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          const AppGap.s20(),
          AppButton(
            label: _submitting ? 'Closing...' : 'Close day',
            isFullWidth: true,
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

class _SheetSummaryRow extends StatelessWidget {
  const _SheetSummaryRow({
    required this.label,
    required this.amount,
    this.valueColor,
    this.emphasized = false,
  });

  final String label;
  final num amount;
  final Color? valueColor;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: emphasized ? colors.textPrimary : colors.textSecondary,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        MoneyText(
          amount: amount,
          currencySymbol: 'Rs.',
          style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
            color: valueColor ?? colors.textPrimary,
            fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class DayBookAccountantExportSheet extends StatefulWidget {
  const DayBookAccountantExportSheet({
    required this.apiService,
    required this.initialFrom,
    required this.initialTo,
    this.branchId,
    super.key,
  });

  final DayBookApiService apiService;
  final String initialFrom;
  final String initialTo;
  final String? branchId;

  static Future<void> show(
    BuildContext context, {
    required DayBookApiService apiService,
    required String initialFrom,
    required String initialTo,
    String? branchId,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: 'Accountant export',
      showCloseButton: true,
      builder: (_) => DayBookAccountantExportSheet(
        apiService: apiService,
        initialFrom: initialFrom,
        initialTo: initialTo,
        branchId: branchId,
      ),
    );
  }

  @override
  State<DayBookAccountantExportSheet> createState() =>
      _DayBookAccountantExportSheetState();
}

class _DayBookAccountantExportSheetState
    extends State<DayBookAccountantExportSheet> {
  AccountingSettingsModel? _settings;
  bool _loadingSettings = true;
  String? _settingsError;

  late String _fromDate;
  late String _toDate;
  String _kind = 'csv';

  bool _exporting = false;
  String? _exportError;
  String? _exportOutput;

  @override
  void initState() {
    super.initState();
    _fromDate = widget.initialFrom;
    _toDate = widget.initialTo;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _loadingSettings = true;
      _settingsError = null;
    });
    try {
      final settings = await widget.apiService.fetchAccountingSettings();
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _loadingSettings = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingSettings = false;
        _settingsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingSettings = false;
        _settingsError = 'Unable to load accounting ledgers.';
      });
    }
  }

  DateTime _parseDateOrNow(String raw) {
    final parts = raw.trim().split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return DateTime(y, m, d);
      }
    }
    return DateTime.now();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _parseDateOrNow(isFrom ? _fromDate : _toDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final formatted = _formatDate(picked);
      if (isFrom) {
        _fromDate = formatted;
      } else {
        _toDate = formatted;
      }
      _exportError = null;
      _exportOutput = null;
    });
  }

  Future<void> _generateExport() async {
    if (_fromDate.trim().isEmpty || _toDate.trim().isEmpty) {
      setState(() => _exportError = 'Select both start and end dates.');
      return;
    }

    setState(() {
      _exporting = true;
      _exportError = null;
      _exportOutput = null;
    });

    try {
      final content = await widget.apiService.fetchAccountingExport(
        from: _fromDate,
        to: _toDate,
        kind: _kind,
        branchId: widget.branchId,
      );
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _exportOutput = content;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _exportError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _exportError = 'Unable to export vouchers. Please try again.';
      });
    }
  }

  Future<void> _copyExport() async {
    final output = _exportOutput;
    if (output == null || output.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: output));
    if (!mounted) return;
    AppSnackbar.success(
      context,
      message: _kind == 'tally'
          ? 'Tally XML copied to clipboard.'
          : 'CSV journal copied to clipboard.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final settings = _settings;
    final output = _exportOutput;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'LEDGER MAPPING',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s8(),
          if (_loadingSettings)
            const SkeletonBox(width: double.infinity, height: 140)
          else if (_settingsError != null)
            ErrorView(
              title: 'Ledgers unavailable',
              message: _settingsError!,
              retryLabel: 'Retry',
              onRetry: _loadSettings,
            )
          else if (settings != null)
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (settings.company.isNotEmpty) ...<Widget>[
                    _LedgerRow(label: 'Company', value: settings.company),
                    const SizedBox(height: 6),
                  ],
                  _LedgerRow(label: 'Income', value: settings.incomeLedger),
                  const SizedBox(height: 6),
                  _LedgerRow(label: 'Goods', value: settings.goodsLedger),
                  const SizedBox(height: 6),
                  _LedgerRow(label: 'VAT', value: settings.vatLedger),
                  const SizedBox(height: 6),
                  _LedgerRow(
                    label: 'Party',
                    value: settings.partyPerPatient
                        ? '${settings.partyLedger} (per patient)'
                        : settings.partyLedger,
                  ),
                  const SizedBox(height: 6),
                  _LedgerRow(label: 'Advance', value: settings.advanceLedger),
                  const AppGap.s8(),
                  const AppDivider(),
                  const AppGap.s8(),
                  _LedgerRow(label: 'Cash', value: settings.modeLedgers.cash),
                  const SizedBox(height: 4),
                  _LedgerRow(label: 'eSewa', value: settings.modeLedgers.esewa),
                  const SizedBox(height: 4),
                  _LedgerRow(
                    label: 'Khalti',
                    value: settings.modeLedgers.khalti,
                  ),
                  const SizedBox(height: 4),
                  _LedgerRow(
                    label: 'Fonepay',
                    value: settings.modeLedgers.fonepay,
                  ),
                  const SizedBox(height: 4),
                  _LedgerRow(label: 'Bank', value: settings.modeLedgers.bank),
                  const SizedBox(height: 4),
                  _LedgerRow(label: 'Card', value: settings.modeLedgers.card),
                ],
              ),
            ),
          const AppGap.s16(),
          Text(
            'EXPORT PERIOD',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s8(),
          Row(
            children: <Widget>[
              Expanded(
                child: _DateRangeButton(
                  label: 'From',
                  value: _fromDate,
                  onTap: () => _pickDate(isFrom: true),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: _DateRangeButton(
                  label: 'To',
                  value: _toDate,
                  onTap: () => _pickDate(isFrom: false),
                ),
              ),
            ],
          ),
          const AppGap.s12(),
          AppSegmentedButton<String>(
            selectedValue: _kind,
            onChanged: (value) => setState(() {
              _kind = value;
              _exportOutput = null;
              _exportError = null;
            }),
            options: const <AppSegmentOption<String>>[
              AppSegmentOption<String>(value: 'csv', label: 'CSV journal'),
              AppSegmentOption<String>(value: 'tally', label: 'Tally XML'),
            ],
          ),
          if (_exportError != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _exportError!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          const AppGap.s16(),
          AppButton(
            label: _exporting ? 'Generating...' : 'Generate export',
            leadingIcon: Icons.file_download_outlined,
            isFullWidth: true,
            onPressed: _exporting ? null : _generateExport,
          ),
          if (output != null) ...<Widget>[
            const AppGap.s16(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _kind == 'tally'
                              ? 'Tally XML ready'
                              : 'CSV journal ready',
                          style: (textTheme.labelMedium ?? const TextStyle())
                              .copyWith(
                                color: colors.success.text,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Text(
                        '${output.split('\n').length} lines',
                        style: AppTextStyles.tabular(
                          (textTheme.labelSmall ?? const TextStyle()).copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (output.trim().isNotEmpty) ...<Widget>[
                    const AppGap.s8(),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 140),
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.border),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          output.length > 1500
                              ? '${output.substring(0, 1500)}\n…'
                              : output,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                fontFamily: 'monospace',
                                color: colors.textSecondary,
                              ),
                        ),
                      ),
                    ),
                  ],
                  const AppGap.s12(),
                  AppButton(
                    label: 'Copy to clipboard',
                    leadingIcon: Icons.copy_rounded,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    isFullWidth: true,
                    onPressed: output.isEmpty ? null : _copyExport,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        SizedBox(
          width: 76,
          child: Text(
            label,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : '—',
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: value.isNotEmpty ? colors.textPrimary : colors.textSubtle,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _DateRangeButton extends StatelessWidget {
  const _DateRangeButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isNotEmpty ? value : 'Select date',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: value.isNotEmpty
                        ? colors.textPrimary
                        : colors.textSubtle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DayBookExpenseCategoriesSheet extends StatefulWidget {
  const DayBookExpenseCategoriesSheet({
    required this.categories,
    this.apiService,
    this.onChanged,
    super.key,
  });

  final List<ExpenseCategoryModel> categories;
  final DayBookApiService? apiService;
  final ValueChanged<List<ExpenseCategoryModel>>? onChanged;

  static Future<bool?> show(
    BuildContext context, {
    required List<ExpenseCategoryModel> categories,
    DayBookApiService? apiService,
    ValueChanged<List<ExpenseCategoryModel>>? onChanged,
  }) {
    return AppBottomSheet.show<bool>(
      context,
      title: 'Expense categories',
      showCloseButton: true,
      builder: (_) => DayBookExpenseCategoriesSheet(
        categories: categories,
        apiService: apiService,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<DayBookExpenseCategoriesSheet> createState() =>
      _DayBookExpenseCategoriesSheetState();
}

class _DayBookExpenseCategoriesSheetState
    extends State<DayBookExpenseCategoriesSheet> {
  final TextEditingController _newNameController = TextEditingController();
  final TextEditingController _editNameController = TextEditingController();

  late List<ExpenseCategoryModel> _categories;
  bool _isAdding = false;
  String? _editingId;
  bool _editActive = true;
  String? _busyId;
  String? _errorMessage;

  bool get _canMutate => widget.apiService != null;

  @override
  void initState() {
    super.initState();
    _categories = List<ExpenseCategoryModel>.of(widget.categories);
  }

  @override
  void dispose() {
    _newNameController.dispose();
    _editNameController.dispose();
    super.dispose();
  }

  void _notifyChanged() {
    widget.onChanged?.call(
      List<ExpenseCategoryModel>.unmodifiable(_categories),
    );
  }

  Future<void> _handleAdd() async {
    final api = widget.apiService;
    if (api == null || _isAdding) return;

    final name = _newNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Enter a category name.');
      return;
    }

    setState(() {
      _isAdding = true;
      _errorMessage = null;
    });

    try {
      final created = await api.createExpenseCategory(
        name: name,
        active: true,
        sort: _categories.length,
      );
      if (!mounted) return;
      setState(() {
        _categories.add(created);
        _newNameController.clear();
        _isAdding = false;
      });
      _notifyChanged();
      AppSnackbar.success(context, message: 'Category added.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isAdding = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isAdding = false;
        _errorMessage = 'Unable to add category. Please try again.';
      });
    }
  }

  void _startEdit(ExpenseCategoryModel category) {
    setState(() {
      _editingId = category.id;
      _editNameController.text = category.name;
      _editActive = category.active;
      _errorMessage = null;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _errorMessage = null;
    });
  }

  Future<void> _saveEdit(ExpenseCategoryModel category) async {
    final api = widget.apiService;
    if (api == null || _busyId != null) return;

    final name = _editNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Category name cannot be empty.');
      return;
    }

    setState(() {
      _busyId = category.id;
      _errorMessage = null;
    });

    try {
      final updated = await api.updateExpenseCategory(
        id: category.id,
        name: name,
        active: _editActive,
      );
      if (!mounted) return;
      setState(() {
        _categories = _categories
            .map((c) => c.id == updated.id ? updated : c)
            .toList();
        _editingId = null;
        _busyId = null;
      });
      _notifyChanged();
      AppSnackbar.success(context, message: 'Category updated.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = 'Unable to update category. Please try again.';
      });
    }
  }

  Future<void> _toggleActive(ExpenseCategoryModel category, bool active) async {
    final api = widget.apiService;
    if (api == null || _busyId != null) return;

    setState(() {
      _busyId = category.id;
      _errorMessage = null;
    });

    try {
      final updated = await api.updateExpenseCategory(
        id: category.id,
        active: active,
      );
      if (!mounted) return;
      setState(() {
        _categories = _categories
            .map((c) => c.id == updated.id ? updated : c)
            .toList();
        _busyId = null;
      });
      _notifyChanged();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = 'Unable to update category. Please try again.';
      });
    }
  }

  Future<void> _confirmDelete(ExpenseCategoryModel category) async {
    final api = widget.apiService;
    if (api == null || _busyId != null) return;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Delete category',
      message:
          'Delete "${category.name}"? Deleting hides this category; old expenses keep it.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _busyId = category.id;
      _errorMessage = null;
    });

    try {
      await api.deleteExpenseCategory(id: category.id);
      if (!mounted) return;
      setState(() {
        _categories.removeWhere((c) => c.id == category.id);
        if (_editingId == category.id) _editingId = null;
        _busyId = null;
      });
      _notifyChanged();
      AppSnackbar.success(context, message: 'Category deleted.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busyId = null;
        _errorMessage = 'Unable to delete category. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (_canMutate) ...<Widget>[
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final stack = constraints.maxWidth < 260 || textScale > 1.25;
                final field = AppTextField(
                  controller: _newNameController,
                  hintText: 'New category name',
                  enabled: !_isAdding,
                  inputFormatters: <TextInputFormatter>[
                    LengthLimitingTextInputFormatter(60),
                  ],
                  onSubmitted: (_) => _handleAdd(),
                );
                final addBtn = AppButton(
                  label: _isAdding ? 'Adding...' : 'Add',
                  leadingIcon: Icons.add_rounded,
                  isFullWidth: stack,
                  onPressed: _isAdding ? null : _handleAdd,
                );
                if (stack) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[field, const AppGap.s8(), addBtn],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: field),
                    const SizedBox(width: AppSpacing.s8),
                    addBtn,
                  ],
                );
              },
            ),
            const AppGap.s12(),
          ],
          if (_errorMessage != null) ...<Widget>[
            Text(
              _errorMessage!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
            const AppGap.s12(),
          ],
          if (_categories.isEmpty)
            const EmptyState(
              icon: Icons.label_outline_rounded,
              title: 'No expense categories',
              message: 'Add a category to classify clinic expenses.',
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(_categories.length, (index) {
                  final category = _categories[index];
                  final isEditingThis = _editingId == category.id;
                  final isBusy = _busyId == category.id;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s16,
                          vertical: 12,
                        ),
                        child: isEditingThis
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _editNameController,
                                    label: 'Category name',
                                    enabled: !isBusy,
                                    inputFormatters: <TextInputFormatter>[
                                      LengthLimitingTextInputFormatter(60),
                                    ],
                                    onSubmitted: (_) => _saveEdit(category),
                                  ),
                                  const AppGap.s8(),
                                  AppSwitchTile(
                                    title: 'Active',
                                    value: _editActive,
                                    enabled: !isBusy,
                                    onChanged: (v) =>
                                        setState(() => _editActive = v),
                                  ),
                                  const AppGap.s8(),
                                  Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: AppSpacing.s8,
                                    runSpacing: AppSpacing.s8,
                                    children: <Widget>[
                                      AppButton(
                                        label: 'Cancel',
                                        variant: AppButtonVariant.secondary,
                                        size: AppButtonSize.compact,
                                        onPressed: isBusy ? null : _cancelEdit,
                                      ),
                                      AppButton(
                                        label: isBusy ? 'Saving...' : 'Save',
                                        size: AppButtonSize.compact,
                                        onPressed: isBusy
                                            ? null
                                            : () => _saveEdit(category),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          category.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              (textTheme.bodyMedium ??
                                                      const TextStyle())
                                                  .copyWith(
                                                    color: colors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.s8),
                                      Flexible(
                                        child: StatusBadge(
                                          label: category.active
                                              ? 'Active'
                                              : 'Inactive',
                                          tone: category.active
                                              ? StatusTone.success
                                              : StatusTone.neutral,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_canMutate) ...<Widget>[
                                    const AppGap.s8(),
                                    Wrap(
                                      alignment: WrapAlignment.end,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: AppSpacing.s8,
                                      runSpacing: AppSpacing.s8,
                                      children: <Widget>[
                                        AppButton(
                                          label: category.active
                                              ? 'Disable'
                                              : 'Enable',
                                          variant: AppButtonVariant.secondary,
                                          size: AppButtonSize.compact,
                                          onPressed: isBusy
                                              ? null
                                              : () => _toggleActive(
                                                  category,
                                                  !category.active,
                                                ),
                                        ),
                                        AppButton(
                                          label: 'Edit',
                                          leadingIcon: Icons.edit_outlined,
                                          variant: AppButtonVariant.secondary,
                                          size: AppButtonSize.compact,
                                          onPressed: isBusy
                                              ? null
                                              : () => _startEdit(category),
                                        ),
                                        AppButton(
                                          label: 'Delete',
                                          leadingIcon:
                                              Icons.delete_outline_rounded,
                                          variant:
                                              AppButtonVariant.dangerOutline,
                                          size: AppButtonSize.compact,
                                          onPressed: isBusy
                                              ? null
                                              : () => _confirmDelete(category),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                      ),
                      if (index < _categories.length - 1) const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class DayBookAddExpenseSheet extends StatefulWidget {
  const DayBookAddExpenseSheet({
    required this.apiService,
    required this.categories,
    required this.initialDate,
    this.branchId,
    this.initialExpense,
    super.key,
  });

  final DayBookApiService apiService;
  final List<ExpenseCategoryModel> categories;
  final String initialDate;
  final String? branchId;
  final ExpenseModel? initialExpense;

  static Future<ExpenseModel?> show(
    BuildContext context, {
    required DayBookApiService apiService,
    required List<ExpenseCategoryModel> categories,
    required String initialDate,
    String? branchId,
    ExpenseModel? initialExpense,
  }) {
    final isEditing = initialExpense != null;
    return AppBottomSheet.show<ExpenseModel>(
      context,
      title: isEditing ? 'Edit expense' : 'Add expense',
      showCloseButton: true,
      builder: (_) => DayBookAddExpenseSheet(
        apiService: apiService,
        categories: categories,
        initialDate: initialDate,
        branchId: branchId,
        initialExpense: initialExpense,
      ),
    );
  }

  @override
  State<DayBookAddExpenseSheet> createState() => _DayBookAddExpenseSheetState();
}

class _DayBookAddExpenseSheetState extends State<DayBookAddExpenseSheet> {
  static const List<AppDropdownOption<String>> _kModeOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(value: 'cash', label: 'Cash'),
        AppDropdownOption<String>(value: 'esewa', label: 'eSewa'),
        AppDropdownOption<String>(value: 'khalti', label: 'Khalti'),
        AppDropdownOption<String>(value: 'fonepay', label: 'Fonepay'),
        AppDropdownOption<String>(value: 'bank', label: 'Bank'),
        AppDropdownOption<String>(value: 'card', label: 'Card'),
      ];

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _paidToController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late String _selectedDate;
  String? _selectedCategoryId;
  String _selectedMode = 'cash';

  String? _categoryError;
  String? _amountError;
  String? _submitError;
  bool _submitting = false;

  bool get _isEditing => widget.initialExpense != null;

  List<ExpenseCategoryModel> get _availableCategories {
    final active = widget.categories.where((c) => c.active).toList();
    final base = active.isNotEmpty ? active : widget.categories.toList();
    final existingId = widget.initialExpense?.category.trim() ?? '';
    if (existingId.isNotEmpty && !base.any((c) => c.id == existingId)) {
      final inactiveMatch = widget.categories
          .where((c) => c.id == existingId)
          .firstOrNull;
      if (inactiveMatch != null) {
        return <ExpenseCategoryModel>[inactiveMatch, ...base];
      }
      final existingName = widget.initialExpense?.categoryName.trim() ?? '';
      if (existingName.isNotEmpty) {
        return <ExpenseCategoryModel>[
          ExpenseCategoryModel(
            id: existingId,
            name: existingName,
            active: false,
            sort: 0,
          ),
          ...base,
        ];
      }
    }
    return base;
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.initialExpense;
    if (existing != null) {
      _selectedDate = existing.date.trim().isNotEmpty
          ? existing.date.trim()
          : (widget.initialDate.trim().isNotEmpty
                ? widget.initialDate.trim()
                : _formatDate(DateTime.now()));
      _selectedCategoryId = existing.category.trim().isNotEmpty
          ? existing.category.trim()
          : null;
      _amountController.text = existing.amount > 0
          ? existing.amount.toStringAsFixed(2)
          : '';
      final mode = existing.mode.trim().toLowerCase();
      _selectedMode = _kModeOptions.any((o) => o.value == mode) ? mode : 'cash';
      _paidToController.text = existing.paidTo;
      _referenceController.text = existing.reference;
      _noteController.text = existing.note;
    } else {
      _selectedDate = widget.initialDate.trim().isNotEmpty
          ? widget.initialDate.trim()
          : _formatDate(DateTime.now());
    }

    final list = _availableCategories;
    if ((_selectedCategoryId == null ||
            !list.any((c) => c.id == _selectedCategoryId)) &&
        list.isNotEmpty) {
      _selectedCategoryId = list.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _paidToController.dispose();
    _referenceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  DateTime _parseDateOrNow(String raw) {
    final parts = raw.trim().split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return DateTime(y, m, d);
      }
    }
    return DateTime.now();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _parseDateOrNow(_selectedDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = _formatDate(picked);
      _submitError = null;
    });
  }

  Future<void> _submit() async {
    final categoryId = _selectedCategoryId?.trim() ?? '';
    final amount = num.tryParse(_amountController.text.trim());

    String? catErr;
    String? amtErr;
    if (categoryId.isEmpty) {
      catErr = 'Select a category.';
    }
    if (amount == null || amount <= 0) {
      amtErr = 'Enter a valid amount greater than 0.';
    }

    if (catErr != null || amtErr != null) {
      setState(() {
        _categoryError = catErr;
        _amountError = amtErr;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _categoryError = null;
      _amountError = null;
      _submitError = null;
    });

    try {
      final existing = widget.initialExpense;
      final saved = existing != null
          ? await widget.apiService.updateExpense(
              id: existing.id,
              date: _selectedDate,
              categoryId: categoryId,
              amount: amount!,
              mode: _selectedMode,
              branchId: existing.branch.isNotEmpty
                  ? existing.branch
                  : widget.branchId,
              paidTo: _paidToController.text,
              reference: _referenceController.text,
              note: _noteController.text,
            )
          : await widget.apiService.createExpense(
              date: _selectedDate,
              categoryId: categoryId,
              amount: amount!,
              mode: _selectedMode,
              branchId: widget.branchId,
              paidTo: _paidToController.text,
              reference: _referenceController.text,
              note: _noteController.text,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitError = _isEditing
            ? 'Unable to update expense. Please try again.'
            : 'Unable to save expense. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final categoryOptions = _availableCategories
        .map((c) => AppDropdownOption<String>(value: c.id, label: c.name))
        .toList(growable: false);
    final validCategory =
        _selectedCategoryId != null &&
            categoryOptions.any((o) => o.value == _selectedCategoryId)
        ? _selectedCategoryId
        : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text.rich(
            TextSpan(
              text: 'Date',
              style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
              ),
              children: <InlineSpan>[
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.danger.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              side: BorderSide(color: colors.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              onTap: _submitting ? null : _pickDate,
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        _selectedDate,
                        style: AppTextStyles.tabular(
                          (textTheme.bodyLarge ?? const TextStyle()).copyWith(
                            fontSize: 16,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: AppSpacing.iconMd,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const AppGap.s12(),
          AppDropdownField<String>(
            label: 'Category',
            hintText: categoryOptions.isEmpty
                ? 'No categories loaded'
                : 'Select category',
            isRequired: true,
            enabled: !_submitting && categoryOptions.isNotEmpty,
            value: validCategory,
            options: categoryOptions,
            errorText: _categoryError,
            onChanged: (value) => setState(() {
              _selectedCategoryId = value;
              _categoryError = null;
            }),
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _amountController,
            label: 'Amount (Rs.)',
            hintText: '0.00',
            isRequired: true,
            enabled: !_submitting,
            errorText: _amountError,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            onChanged: (_) {
              if (_amountError != null) {
                setState(() => _amountError = null);
              }
            },
          ),
          const AppGap.s12(),
          AppDropdownField<String>(
            label: 'Paid by (mode)',
            isRequired: true,
            enabled: !_submitting,
            value: _selectedMode,
            options: _kModeOptions,
            onChanged: (value) {
              if (value == null) return;
              setState(() => _selectedMode = value);
            },
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _paidToController,
            label: 'Paid to',
            hintText: 'Vendor or person name',
            enabled: !_submitting,
            textCapitalization: TextCapitalization.words,
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _referenceController,
            label: 'Bill / voucher no',
            hintText: 'e.g. VCH-001',
            enabled: !_submitting,
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _noteController,
            label: 'Note',
            hintText: 'Optional expense details',
            enabled: !_submitting,
            maxLines: 3,
            minLines: 2,
          ),
          if (_submitError != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _submitError!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          const AppGap.s20(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 250 || textScale > 1.25;
              final cancelBtn = AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context).pop(),
              );
              final saveBtn = AppButton(
                label: _submitting
                    ? 'Saving...'
                    : (_isEditing ? 'Save changes' : 'Save'),
                isFullWidth: true,
                onPressed: _submitting ? null : _submit,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    saveBtn,
                    const AppGap.s8(),
                    cancelBtn,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: cancelBtn),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: saveBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
