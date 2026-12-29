import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/new_patient_models.dart';
import '../data/patient_form_options_model.dart';
import '../data/patient_model.dart';
import '../data/patients_api_service.dart';

class NewPatientPage extends StatefulWidget {
  const NewPatientPage({
    required this.strings,
    required this.onSaveAndBook,
    this.apiService,
    this.initialFormSettings,
    this.loadFormConfig = true,
    this.provinceOptions = const <AppDropdownOption<String>>[],
    this.physiotherapistOptions = const <AppDropdownOption<String>>[],
    this.referralSourceOptions = const <AppDropdownOption<String>>[],
    this.bloodGroupOptions = const <AppDropdownOption<String>>[],
    this.maritalStatusOptions = const <AppDropdownOption<String>>[],
    this.dateOfBirthDisplay,
    this.onDateOfBirthTap,
    this.initialReferredFrom,
    this.onOpenExistingPatient,
    this.onCancel,
    this.isSubmitting = false,
    this.banner,
    super.key,
  });

  final NewPatientScreenStrings strings;
  final ValueChanged<NewPatientFormData> onSaveAndBook;
  final PatientsApiService? apiService;
  final PatientFormSettingsModel? initialFormSettings;
  final bool loadFormConfig;
  final List<AppDropdownOption<String>> provinceOptions;
  final List<AppDropdownOption<String>> physiotherapistOptions;
  final List<AppDropdownOption<String>> referralSourceOptions;
  final List<AppDropdownOption<String>> bloodGroupOptions;
  final List<AppDropdownOption<String>> maritalStatusOptions;
  final String? dateOfBirthDisplay;
  final VoidCallback? onDateOfBirthTap;
  final String? initialReferredFrom;
  final ValueChanged<PatientModel>? onOpenExistingPatient;
  final VoidCallback? onCancel;
  final bool isSubmitting;
  final Widget? banner;

  @override
  State<NewPatientPage> createState() => _NewPatientPageState();
}

class _NewPatientPageState extends State<NewPatientPage> {
  final _formKey = GlobalKey<FormState>();

  late final PatientsApiService _api;
  PatientFormSettingsModel? _formSettings;
  List<AppDropdownOption<String>> _physioOptions =
      const <AppDropdownOption<String>>[];
  bool _isLoadingSettings = false;
  bool _isLoadingPhysios = false;
  String? _settingsError;
  String? _physiosError;

  Timer? _duplicateDebounce;
  int _duplicateRequestId = 0;
  bool _isCheckingDuplicates = false;
  String? _lastCheckedDuplicateKey;
  List<PatientModel> _duplicateMatches = const <PatientModel>[];

  final _mobileController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _ageController = TextEditingController();

  final _alternatePhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _districtController = TextEditingController();
  final _municipalityController = TextEditingController();
  final _wardController = TextEditingController();
  final _toleController = TextEditingController();

  final _emergencyNameController = TextEditingController();
  final _emergencyRelationController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();

  final _tagsController = TextEditingController();
  final _occupationController = TextEditingController();
  final _citizenshipController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedGender = 'male';
  String _ageMode = 'age';
  DateTime? _selectedDob;
  String? _dobError;
  String? _selectedProvince;
  String? _selectedPhysiotherapist;
  String? _selectedReferredFrom;
  String? _selectedBloodGroup;
  String? _selectedMaritalStatus;
  bool _consentTreatment = true;
  bool _consentShareProgress = false;
  bool _consentMarketing = false;

  bool _isFieldRequired(String key) => _formSettings?.isRequired(key) ?? false;

  String? _requiredTextValidator(String? value, String label) {
    return Validators.required(value, message: '$label is required.');
  }

  String? get _effectiveDobDisplay {
    final external = widget.dateOfBirthDisplay?.trim();
    if (external != null && external.isNotEmpty) return external;
    final dob = _selectedDob;
    if (dob == null) return null;
    final y = dob.year.toString().padLeft(4, '0');
    final m = dob.month.toString().padLeft(2, '0');
    final d = dob.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int? get _computedDobAge {
    final dob = _selectedDob;
    if (dob == null) return null;
    final now = DateTime.now();
    var age = now.year - dob.year;
    final hasHadBirthday =
        now.month > dob.month || (now.month == dob.month && now.day >= dob.day);
    if (!hasHadBirthday) age--;
    return age < 0 ? 0 : age;
  }

  String? get _dobHelperText {
    final age = _computedDobAge;
    if (age == null) return null;
    final seniorAge = _formSettings?.seniorAge ?? 0;
    if (seniorAge > 0 && age >= seniorAge) {
      return '$age years · Senior citizen ($seniorAge+).';
    }
    return '$age years old';
  }

  Future<void> _pickDateOfBirth() async {
    if (widget.onDateOfBirthTap != null) {
      widget.onDateOfBirthTap!();
      return;
    }
    context.hideKeyboard();
    final now = DateTime.now();
    final defaultInitial = DateTime(now.year - 25, now.month, now.day);
    final initial = _selectedDob ?? defaultInitial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: widget.strings.dobLabel,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _selectedDob = DateTime(picked.year, picked.month, picked.day);
      _dobError = null;
    });
    _scheduleDuplicateCheck();
  }

  String? get _seniorAgeHelper {
    final seniorAge = _formSettings?.seniorAge ?? 0;
    if (seniorAge <= 0) return null;
    final age = int.tryParse(_ageController.text.trim());
    if (age == null || age < seniorAge) return null;
    return 'Senior citizen ($seniorAge+).';
  }

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? PatientsApiService();
    _formSettings = widget.initialFormSettings;
    _physioOptions = widget.physiotherapistOptions;
    _selectedReferredFrom = widget.initialReferredFrom;
    _ageController.addListener(_onAgeChanged);
    _mobileController.addListener(_scheduleDuplicateCheck);
    _firstNameController.addListener(_scheduleDuplicateCheck);
    _lastNameController.addListener(_scheduleDuplicateCheck);
    if (widget.loadFormConfig) {
      _loadRemoteConfig();
    }
  }

  void _onAgeChanged() {
    if (mounted && (_formSettings?.seniorAge ?? 0) > 0) {
      setState(() {});
    }
    _scheduleDuplicateCheck();
  }

  String _buildDuplicateKey({
    required String phone,
    required String firstName,
    required String lastName,
    required int? age,
    required String? dob,
  }) {
    return '$phone|${firstName.toLowerCase()}|${lastName.toLowerCase()}|${age ?? ''}|${dob ?? ''}';
  }

  void _scheduleDuplicateCheck() {
    if (!widget.loadFormConfig) return;
    _duplicateDebounce?.cancel();
    final phone = _mobileController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final isDobMode = _ageMode == 'dob';
    final age = isDobMode ? null : int.tryParse(_ageController.text.trim());
    final dob = isDobMode ? _effectiveDobDisplay : null;
    final hasPhone = phone.length >= 10;
    final hasDob = dob != null && dob.isNotEmpty;
    final hasNameAndAge =
        firstName.length >= 2 && (isDobMode ? hasDob : age != null);

    if (!hasPhone && !hasNameAndAge) {
      _lastCheckedDuplicateKey = null;
      if (_duplicateMatches.isNotEmpty || _isCheckingDuplicates) {
        setState(() {
          _duplicateMatches = const <PatientModel>[];
          _isCheckingDuplicates = false;
        });
      }
      return;
    }

    final key = _buildDuplicateKey(
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      age: age,
      dob: dob,
    );
    if (key == _lastCheckedDuplicateKey) return;

    _duplicateDebounce = Timer(
      const Duration(milliseconds: 700),
      _runDuplicateCheck,
    );
  }

  Future<List<PatientModel>> _runDuplicateCheck() async {
    final phone = _mobileController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final isDobMode = _ageMode == 'dob';
    final age = isDobMode ? null : int.tryParse(_ageController.text.trim());
    final dob = isDobMode ? _effectiveDobDisplay : null;
    final key = _buildDuplicateKey(
      phone: phone,
      firstName: firstName,
      lastName: lastName,
      age: age,
      dob: dob,
    );

    if (key == _lastCheckedDuplicateKey) {
      return _duplicateMatches;
    }

    _lastCheckedDuplicateKey = key;
    final requestId = ++_duplicateRequestId;

    if (mounted) {
      setState(() => _isCheckingDuplicates = true);
    }

    try {
      final matches = await _api.checkDuplicates(
        phone: phone,
        firstName: firstName,
        lastName: lastName,
        ageYears: age,
        dob: dob,
      );
      if (!mounted || requestId != _duplicateRequestId) return matches;
      setState(() {
        _duplicateMatches = matches;
        _isCheckingDuplicates = false;
      });
      return matches;
    } catch (_) {
      if (requestId == _duplicateRequestId) {
        _lastCheckedDuplicateKey = null;
      }
      if (!mounted || requestId != _duplicateRequestId) {
        return const <PatientModel>[];
      }
      setState(() => _isCheckingDuplicates = false);
      return const <PatientModel>[];
    }
  }

  Future<void> _loadRemoteConfig() async {
    await Future.wait<void>(<Future<void>>[
      _loadFormSettings(),
      _loadPhysios(),
    ]);
  }

  Future<void> _loadFormSettings() async {
    if (mounted) {
      setState(() {
        _isLoadingSettings = true;
        _settingsError = null;
      });
    }

    try {
      final settings = await _api.fetchPatientFormSettings();
      if (!mounted) return;
      setState(() {
        _formSettings = settings;
        _isLoadingSettings = false;
        _settingsError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingSettings = false;
        _settingsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingSettings = false;
        _settingsError = 'Unable to load form settings.';
      });
    }
  }

  Future<void> _loadPhysios() async {
    if (mounted) {
      setState(() {
        _isLoadingPhysios = true;
        _physiosError = null;
      });
    }

    try {
      final physios = await _api.fetchPatientPhysios();
      if (!mounted) return;
      final options = physios
          .map((p) => AppDropdownOption<String>(value: p.id, label: p.name))
          .toList();
      final validIds = options.map((o) => o.value).toSet();
      setState(() {
        _physioOptions = options;
        if (_selectedPhysiotherapist != null &&
            !validIds.contains(_selectedPhysiotherapist)) {
          _selectedPhysiotherapist = null;
        }
        _isLoadingPhysios = false;
        _physiosError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingPhysios = false;
        _physiosError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingPhysios = false;
        _physiosError = 'Unable to load physiotherapists.';
      });
    }
  }

  @override
  void dispose() {
    _duplicateDebounce?.cancel();
    _mobileController.removeListener(_scheduleDuplicateCheck);
    _firstNameController.removeListener(_scheduleDuplicateCheck);
    _lastNameController.removeListener(_scheduleDuplicateCheck);
    _ageController.removeListener(_onAgeChanged);
    _mobileController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    _alternatePhoneController.dispose();
    _emailController.dispose();
    _districtController.dispose();
    _municipalityController.dispose();
    _wardController.dispose();
    _toleController.dispose();
    _emergencyNameController.dispose();
    _emergencyRelationController.dispose();
    _emergencyPhoneController.dispose();
    _tagsController.dispose();
    _occupationController.dispose();
    _citizenshipController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    context.hideKeyboard();
    final isDobMode = _ageMode == 'dob';
    final formValid = _formKey.currentState?.validate() ?? false;
    final effectiveDob = _effectiveDobDisplay;
    final hasDob = effectiveDob != null && effectiveDob.isNotEmpty;

    if ((isDobMode || _isFieldRequired('dob')) && !hasDob && isDobMode) {
      setState(() => _dobError = widget.strings.dobRequiredError);
      return;
    }
    if (_dobError != null) {
      setState(() => _dobError = null);
    }
    if (!formValid) return;

    if (widget.loadFormConfig) {
      _duplicateDebounce?.cancel();
      final phone = _mobileController.text.trim();
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final age = isDobMode ? null : int.tryParse(_ageController.text.trim());
      final key = _buildDuplicateKey(
        phone: phone,
        firstName: firstName,
        lastName: lastName,
        age: age,
        dob: isDobMode ? effectiveDob : null,
      );
      final matches = key == _lastCheckedDuplicateKey
          ? _duplicateMatches
          : await _runDuplicateCheck();
      if (!mounted) return;
      if (matches.isNotEmpty) {
        final preview = matches
            .take(3)
            .map(
              (m) => m.patientCode.isNotEmpty
                  ? '${m.fullName} (${m.patientCode})'
                  : m.fullName,
            )
            .join(', ');
        final proceed = await AppConfirmDialog.show(
          context,
          title: 'Possible duplicate patient',
          message:
              'A similar patient already exists: $preview. Register a new record anyway?',
          confirmLabel: 'Register anyway',
          cancelLabel: 'Review',
        );
        if (!mounted || !proceed) return;
      }
    }

    final ageText = _ageController.text.trim();
    widget.onSaveAndBook(
      NewPatientFormData(
        mobile: _mobileController.text.trim(),
        genderId: _selectedGender,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        useDateOfBirth: isDobMode,
        age: isDobMode || ageText.isEmpty ? null : int.tryParse(ageText),
        dateOfBirth: isDobMode ? effectiveDob : null,
        alternatePhone: _alternatePhoneController.text.trim(),
        email: _emailController.text.trim(),
        province: _selectedProvince,
        district: _districtController.text.trim(),
        municipality: _municipalityController.text.trim(),
        ward: _wardController.text.trim(),
        tole: _toleController.text.trim(),
        emergencyName: _emergencyNameController.text.trim(),
        emergencyRelation: _emergencyRelationController.text.trim(),
        emergencyPhone: _emergencyPhoneController.text.trim(),
        physiotherapistId: _selectedPhysiotherapist,
        referredFrom: _selectedReferredFrom,
        tags: _tagsController.text.trim(),
        occupation: _occupationController.text.trim(),
        citizenshipNumber: _citizenshipController.text.trim(),
        bloodGroup: _selectedBloodGroup,
        maritalStatus: _selectedMaritalStatus,
        notes: _notesController.text.trim(),
        consentTreatment: _consentTreatment,
        consentShareProgress: _consentShareProgress,
        consentMarketing: _consentMarketing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = widget.strings;
    final enabled = !widget.isSubmitting;
    final isDobMode = _ageMode == 'dob';
    final isLoadingConfig = _isLoadingSettings || _isLoadingPhysios;
    final districtRequired = _isFieldRequired('district');
    final hasRequiredOther = _formSettings?.hasRequiredOtherDetail ?? false;

    return AppBlockingOverlay(
      isLoading: widget.isSubmitting,
      message: s.savingMessage,
      child: AppScaffold(
        usePagePadding: false,
        banner: widget.banner,
        appBar: AppAppBar(title: s.pageTitle, toolbarHeight: 60),
        bottomActionBar: AppBottomActionBar(
          header: Row(
            children: <Widget>[
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Text(
                  s.requiredNote,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          primaryLabel: s.registerPatientLabel,
          isPrimaryLoading: widget.isSubmitting,
          isPrimaryEnabled: enabled,
          respectKeyboardInsets: false,
          onPrimary: _handleSubmit,
        ),
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isLoadingConfig)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: colors.brandPrimary,
                  backgroundColor: colors.border,
                ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.s16,
                    AppSpacing.pageMargin,
                    AppSpacing.s32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (_settingsError != null) ...<Widget>[
                        AppBanner(
                          title: _settingsError!,
                          tone: StatusTone.warning,
                          actionLabel: 'Retry',
                          onAction: _loadFormSettings,
                        ),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                      _PatientFormCard(
                        icon: Icons.person_outline_rounded,
                        title: s.patientSectionTitle,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AppPhoneField(
                                controller: _mobileController,
                                label: s.mobileLabel,
                                prefixText: s.mobilePrefix,
                                hintText: s.mobileHint,
                                isRequired: true,
                                enabled: enabled,
                                textInputAction: TextInputAction.next,
                                validator: (v) => Validators.compose(
                                  v,
                                  <String? Function(String?)>[
                                    (val) => Validators.required(
                                      val,
                                      message: s.mobileRequiredError,
                                    ),
                                    (val) => Validators.nepaliMobile(
                                      val,
                                      allowEmpty: false,
                                      message: s.mobileInvalidError,
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                child: _duplicateMatches.isNotEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpacing.s12,
                                        ),
                                        child: _DuplicateMatchesNotice(
                                          matches: _duplicateMatches,
                                          onTapMatch:
                                              widget.onOpenExistingPatient,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                          _LabeledControl(
                            label: s.genderLabel,
                            isRequired: true,
                            enabled: enabled,
                            child: AppSegmentedButton<String>(
                              enabled: enabled,
                              selectedValue: _selectedGender,
                              onChanged: (value) =>
                                  setState(() => _selectedGender = value),
                              options: <AppSegmentOption<String>>[
                                AppSegmentOption<String>(
                                  value: 'male',
                                  label: s.maleLabel,
                                ),
                                AppSegmentOption<String>(
                                  value: 'female',
                                  label: s.femaleLabel,
                                ),
                                AppSegmentOption<String>(
                                  value: 'other',
                                  label: s.otherGenderLabel,
                                ),
                              ],
                            ),
                          ),
                          _ResponsivePair(
                            first: AppTextField(
                              controller: _firstNameController,
                              label: s.firstNameLabel,
                              hintText: s.firstNameHint,
                              isRequired: true,
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: (v) => Validators.required(
                                v,
                                message: s.firstNameRequiredError,
                              ),
                            ),
                            second: AppTextField(
                              controller: _lastNameController,
                              label: s.lastNameLabel,
                              hintText: s.lastNameHint,
                              isRequired: _isFieldRequired('last_name'),
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('last_name')
                                  ? (v) => _requiredTextValidator(
                                      v,
                                      s.lastNameLabel,
                                    )
                                  : null,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              AppSegmentedButton<String>(
                                enabled: enabled,
                                selectedValue: _ageMode,
                                onChanged: (value) => setState(() {
                                  _ageMode = value;
                                  _dobError = null;
                                }),
                                options: <AppSegmentOption<String>>[
                                  AppSegmentOption<String>(
                                    value: 'age',
                                    label: s.ageModeLabel,
                                  ),
                                  AppSegmentOption<String>(
                                    value: 'dob',
                                    label: s.dobModeLabel,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                child: !isDobMode
                                    ? KeyedSubtree(
                                        key: const ValueKey<String>('age'),
                                        child: AppTextField(
                                          controller: _ageController,
                                          label: s.ageLabel,
                                          hintText: s.ageHint,
                                          helperText: _seniorAgeHelper,
                                          isRequired: true,
                                          enabled: enabled,
                                          keyboardType: TextInputType.number,
                                          textInputAction: TextInputAction.next,
                                          inputFormatters:
                                              AppInputFormatters.digitsOnly(
                                                maxLength: 3,
                                              ),
                                          validator: (v) => Validators.compose(
                                            v,
                                            <String? Function(String?)>[
                                              (val) => Validators.required(
                                                val,
                                                message: s.ageRequiredError,
                                              ),
                                              (val) => Validators.ageRange(
                                                val,
                                                allowEmpty: false,
                                                message: s.ageRangeError,
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : KeyedSubtree(
                                        key: const ValueKey<String>('dob'),
                                        child: AppDateFieldShell(
                                          label: s.dobLabel,
                                          valueText: _effectiveDobDisplay,
                                          hintText: s.dobHint,
                                          helperText: _dobHelperText,
                                          isRequired: true,
                                          enabled: enabled,
                                          errorText: _dobError,
                                          clearTooltip: 'Clear date',
                                          onClear:
                                              _selectedDob != null &&
                                                  widget.onDateOfBirthTap ==
                                                      null
                                              ? () => setState(
                                                  () => _selectedDob = null,
                                                )
                                              : null,
                                          onTap: _pickDateOfBirth,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _PatientFormCard(
                        icon: Icons.location_on_outlined,
                        title: s.contactSectionTitle,
                        children: <Widget>[
                          AppPhoneField(
                            controller: _alternatePhoneController,
                            label: s.alternatePhoneLabel,
                            prefixText: s.mobilePrefix,
                            hintText: s.alternatePhoneHint,
                            isRequired: _isFieldRequired('alt_phone'),
                            enabled: enabled,
                            textInputAction: TextInputAction.next,
                            validator: (v) => Validators.compose(
                              v,
                              <String? Function(String?)>[
                                if (_isFieldRequired('alt_phone'))
                                  (val) => _requiredTextValidator(
                                    val,
                                    s.alternatePhoneLabel,
                                  ),
                                (val) => Validators.nepaliMobile(
                                  val,
                                  allowEmpty: !_isFieldRequired('alt_phone'),
                                  message: s.mobileInvalidError,
                                ),
                              ],
                            ),
                          ),
                          AppTextField(
                            controller: _emailController,
                            label: s.emailLabel,
                            hintText: s.emailHint,
                            isRequired: _isFieldRequired('email'),
                            enabled: enabled,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              AppInputFormatters.noLeadingSpace(),
                            ],
                            validator: (v) => Validators.compose(
                              v,
                              <String? Function(String?)>[
                                if (_isFieldRequired('email'))
                                  (val) =>
                                      _requiredTextValidator(val, s.emailLabel),
                                (val) => Validators.email(
                                  val,
                                  allowEmpty: !_isFieldRequired('email'),
                                  message: s.emailInvalidError,
                                ),
                              ],
                            ),
                          ),
                          AppDropdownField<String>(
                            label: s.provinceLabel,
                            hintText: s.dropdownPlaceholder,
                            isRequired: _isFieldRequired('province'),
                            enabled: enabled,
                            value: _selectedProvince,
                            options: widget.provinceOptions,
                            validator: _isFieldRequired('province')
                                ? (v) => (v == null || v.isEmpty)
                                      ? '${s.provinceLabel} is required.'
                                      : null
                                : null,
                            onChanged: (value) =>
                                setState(() => _selectedProvince = value),
                          ),
                          AppTextField(
                            controller: _districtController,
                            label: s.districtLabel,
                            hintText: s.districtHint,
                            isRequired: districtRequired,
                            enabled: enabled,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              AppInputFormatters.noLeadingSpace(),
                            ],
                            validator: districtRequired
                                ? (v) => Validators.required(
                                    v,
                                    message: s.districtRequiredError,
                                  )
                                : null,
                          ),
                          AppTextField(
                            controller: _municipalityController,
                            label: s.municipalityLabel,
                            hintText: s.municipalityHint,
                            isRequired: _isFieldRequired('municipality'),
                            enabled: enabled,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              AppInputFormatters.noLeadingSpace(),
                            ],
                            validator: _isFieldRequired('municipality')
                                ? (v) => _requiredTextValidator(
                                    v,
                                    s.municipalityLabel,
                                  )
                                : null,
                          ),
                          _ResponsivePair(
                            firstFlex: 1,
                            secondFlex: 2,
                            first: AppTextField(
                              controller: _wardController,
                              label: s.wardLabel,
                              hintText: s.wardHint,
                              isRequired: _isFieldRequired('ward'),
                              enabled: enabled,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: AppInputFormatters.digitsOnly(
                                maxLength: 2,
                              ),
                              validator: _isFieldRequired('ward')
                                  ? (v) =>
                                        _requiredTextValidator(v, s.wardLabel)
                                  : null,
                            ),
                            second: AppTextField(
                              controller: _toleController,
                              label: s.toleLabel,
                              hintText: s.toleHint,
                              isRequired: _isFieldRequired('tole'),
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('tole')
                                  ? (v) =>
                                        _requiredTextValidator(v, s.toleLabel)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _PatientFormCard(
                        icon: Icons.contact_emergency_outlined,
                        title: s.emergencySectionTitle,
                        children: <Widget>[
                          _ResponsivePair(
                            first: AppTextField(
                              controller: _emergencyNameController,
                              label: s.emergencyNameLabel,
                              hintText: s.emergencyNameHint,
                              isRequired: _isFieldRequired('emergency_name'),
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('emergency_name')
                                  ? (v) => _requiredTextValidator(
                                      v,
                                      s.emergencyNameLabel,
                                    )
                                  : null,
                            ),
                            second: AppTextField(
                              controller: _emergencyRelationController,
                              label: s.emergencyRelationLabel,
                              hintText: s.emergencyRelationHint,
                              isRequired: _isFieldRequired(
                                'emergency_relation',
                              ),
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('emergency_relation')
                                  ? (v) => _requiredTextValidator(
                                      v,
                                      s.emergencyRelationLabel,
                                    )
                                  : null,
                            ),
                          ),
                          AppPhoneField(
                            controller: _emergencyPhoneController,
                            label: s.emergencyPhoneLabel,
                            prefixText: s.mobilePrefix,
                            hintText: s.emergencyPhoneHint,
                            isRequired: _isFieldRequired('emergency_phone'),
                            enabled: enabled,
                            textInputAction: TextInputAction.next,
                            validator: (v) => Validators.compose(
                              v,
                              <String? Function(String?)>[
                                if (_isFieldRequired('emergency_phone'))
                                  (val) => _requiredTextValidator(
                                    val,
                                    s.emergencyPhoneLabel,
                                  ),
                                (val) => Validators.nepaliMobile(
                                  val,
                                  allowEmpty: !_isFieldRequired(
                                    'emergency_phone',
                                  ),
                                  message: s.mobileInvalidError,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _PatientFormCard(
                        icon: Icons.local_hospital_outlined,
                        title: s.clinicSectionTitle,
                        children: <Widget>[
                          if (_isLoadingPhysios && _physioOptions.isEmpty)
                            const SkeletonBox(
                              width: double.infinity,
                              height: 52,
                            )
                          else if (_physiosError != null &&
                              _physioOptions.isEmpty)
                            AppBanner(
                              title: _physiosError!,
                              tone: StatusTone.danger,
                              actionLabel: 'Retry',
                              onAction: _loadPhysios,
                            )
                          else
                            AppDropdownField<String>(
                              label: s.physiotherapistLabel,
                              hintText: s.dropdownPlaceholder,
                              isRequired: _isFieldRequired('assigned_physio'),
                              enabled: enabled,
                              value: _selectedPhysiotherapist,
                              options: _physioOptions,
                              validator: _isFieldRequired('assigned_physio')
                                  ? (v) => (v == null || v.isEmpty)
                                        ? '${s.physiotherapistLabel} is required.'
                                        : null
                                  : null,
                              onChanged: (value) => setState(
                                () => _selectedPhysiotherapist = value,
                              ),
                            ),
                          AppDropdownField<String>(
                            label: s.referredFromLabel,
                            hintText: s.dropdownPlaceholder,
                            enabled: enabled,
                            value: _selectedReferredFrom,
                            options: widget.referralSourceOptions,
                            onChanged: (value) =>
                                setState(() => _selectedReferredFrom = value),
                          ),
                          AppTextField(
                            controller: _tagsController,
                            label: s.tagsLabel,
                            hintText: s.tagsHint,
                            helperText: s.tagsHelperText,
                            enabled: enabled,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              AppInputFormatters.noLeadingSpace(),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      AppExpandableSection(
                        key: ValueKey<bool>(hasRequiredOther),
                        title: s.otherDetailsTitle,
                        summary: hasRequiredOther ? 'Required' : 'Optional',
                        initiallyExpanded: hasRequiredOther,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AppTextField(
                              controller: _occupationController,
                              label: s.occupationLabel,
                              hintText: s.occupationHint,
                              isRequired: _isFieldRequired('occupation'),
                              enabled: enabled,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('occupation')
                                  ? (v) => _requiredTextValidator(
                                      v,
                                      s.occupationLabel,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppTextField(
                              controller: _citizenshipController,
                              label: s.citizenshipLabel,
                              hintText: s.citizenshipHint,
                              isRequired: _isFieldRequired('citizenship_no'),
                              enabled: enabled,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              validator: _isFieldRequired('citizenship_no')
                                  ? (v) => _requiredTextValidator(
                                      v,
                                      s.citizenshipLabel,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            _ResponsivePair(
                              first: AppDropdownField<String>(
                                label: s.bloodGroupLabel,
                                hintText: s.dropdownPlaceholder,
                                isRequired: _isFieldRequired('blood_group'),
                                enabled: enabled,
                                value: _selectedBloodGroup,
                                options: widget.bloodGroupOptions,
                                validator: _isFieldRequired('blood_group')
                                    ? (v) => (v == null || v.isEmpty)
                                          ? '${s.bloodGroupLabel} is required.'
                                          : null
                                    : null,
                                onChanged: (value) =>
                                    setState(() => _selectedBloodGroup = value),
                              ),
                              second: AppDropdownField<String>(
                                label: s.maritalStatusLabel,
                                hintText: s.dropdownPlaceholder,
                                enabled: enabled,
                                value: _selectedMaritalStatus,
                                options: widget.maritalStatusOptions,
                                onChanged: (value) => setState(
                                  () => _selectedMaritalStatus = value,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppMultilineField(
                              controller: _notesController,
                              label: s.notesLabel,
                              hintText: s.notesHint,
                              enabled: enabled,
                              minLines: 3,
                              maxLines: 5,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _PatientFormCard(
                        icon: Icons.verified_user_outlined,
                        title: s.consentSectionTitle,
                        fieldSpacing: 0,
                        children: <Widget>[
                          AppCheckboxTile(
                            title: s.consentTreatmentLabel,
                            value: _consentTreatment,
                            enabled: enabled,
                            onChanged: (next) =>
                                setState(() => _consentTreatment = next),
                          ),
                          const AppDivider(),
                          AppCheckboxTile(
                            title: s.consentShareProgressLabel,
                            value: _consentShareProgress,
                            enabled: enabled,
                            onChanged: (next) =>
                                setState(() => _consentShareProgress = next),
                          ),
                          const AppDivider(),
                          AppCheckboxTile(
                            title: s.consentMarketingLabel,
                            value: _consentMarketing,
                            enabled: enabled,
                            onChanged: (next) =>
                                setState(() => _consentMarketing = next),
                          ),
                        ],
                      ),
                    ],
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

class _PatientFormCard extends StatelessWidget {
  const _PatientFormCard({
    required this.icon,
    required this.title,
    required this.children,
    this.fieldSpacing = AppSpacing.s16,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final double fieldSpacing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      header: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(children.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < children.length - 1 ? fieldSpacing : 0,
            ),
            child: children[index],
          );
        }),
      ),
    );
  }
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
  });

  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 280 || textScale > 1.15) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              first,
              const SizedBox(height: AppSpacing.s16),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(flex: firstFlex, child: first),
            const SizedBox(width: AppSpacing.s12),
            Expanded(flex: secondFlex, child: second),
          ],
        );
      },
    );
  }
}

class _DuplicateMatchesNotice extends StatelessWidget {
  const _DuplicateMatchesNotice({required this.matches, this.onTapMatch});

  final List<PatientModel> matches;
  final ValueChanged<PatientModel>? onTapMatch;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final warning = colors.warning;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: warning.fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: warning.border),
      ),
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.warning_amber_rounded, size: 16, color: warning.text),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  matches.length == 1
                      ? 'Possible duplicate found'
                      : '${matches.length} possible duplicates found',
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: warning.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          ...List<Widget>.generate(matches.length, (index) {
            final match = matches[index];
            final meta = <String>[
              if (match.patientCode.isNotEmpty) match.patientCode,
              if (match.ageGenderLabel.isNotEmpty) match.ageGenderLabel,
              if (match.phone.isNotEmpty) match.phone,
              if (match.district.isNotEmpty) match.district,
            ].join(' · ');

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < matches.length - 1 ? AppSpacing.s8 : 0,
              ),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: warning.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onTapMatch != null ? () => onTapMatch!(match) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                match.fullName.isNotEmpty
                                    ? match.fullName
                                    : match.patientCode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (textTheme.bodyMedium ?? const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                              ),
                              if (meta.isNotEmpty)
                                Text(
                                  meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.tabular(
                                    (textTheme.bodySmall ?? const TextStyle())
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onTapMatch != null)
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: colors.textSubtle,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LabeledControl extends StatelessWidget {
  const _LabeledControl({
    required this.label,
    required this.child,
    this.isRequired = false,
    this.enabled = true,
  });

  final String label;
  final Widget child;
  final bool isRequired;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: enabled ? colors.textPrimary : colors.textSubtle,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text.rich(
          TextSpan(
            text: label,
            style: labelStyle,
            children: <InlineSpan>[
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: labelStyle.copyWith(color: colors.danger.text),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        child,
      ],
    );
  }
}
