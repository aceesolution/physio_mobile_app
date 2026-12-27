import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/new_patient_models.dart';

class NewPatientPage extends StatefulWidget {
  const NewPatientPage({
    required this.strings,
    required this.onSaveAndBook,
    this.provinceOptions = const <AppDropdownOption<String>>[],
    this.physiotherapistOptions = const <AppDropdownOption<String>>[],
    this.referralSourceOptions = const <AppDropdownOption<String>>[],
    this.bloodGroupOptions = const <AppDropdownOption<String>>[],
    this.maritalStatusOptions = const <AppDropdownOption<String>>[],
    this.dateOfBirthDisplay,
    this.onDateOfBirthTap,
    this.initialReferredFrom,
    this.onCancel,
    this.isSubmitting = false,
    this.banner,
    super.key,
  });

  final NewPatientScreenStrings strings;
  final ValueChanged<NewPatientFormData> onSaveAndBook;
  final List<AppDropdownOption<String>> provinceOptions;
  final List<AppDropdownOption<String>> physiotherapistOptions;
  final List<AppDropdownOption<String>> referralSourceOptions;
  final List<AppDropdownOption<String>> bloodGroupOptions;
  final List<AppDropdownOption<String>> maritalStatusOptions;
  final String? dateOfBirthDisplay;
  final VoidCallback? onDateOfBirthTap;
  final String? initialReferredFrom;
  final VoidCallback? onCancel;
  final bool isSubmitting;
  final Widget? banner;

  @override
  State<NewPatientPage> createState() => _NewPatientPageState();
}

class _NewPatientPageState extends State<NewPatientPage> {
  final _formKey = GlobalKey<FormState>();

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
  String? _dobError;
  String? _selectedProvince;
  String? _selectedPhysiotherapist;
  String? _selectedReferredFrom;
  String? _selectedBloodGroup;
  String? _selectedMaritalStatus;
  bool _consentTreatment = true;
  bool _consentShareProgress = false;
  bool _consentMarketing = false;

  @override
  void initState() {
    super.initState();
    _selectedReferredFrom = widget.initialReferredFrom;
  }

  @override
  void dispose() {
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

  void _handleSubmit() {
    context.hideKeyboard();
    final isDobMode = _ageMode == 'dob';
    final formValid = _formKey.currentState?.validate() ?? false;
    final hasDob =
        widget.dateOfBirthDisplay != null &&
        widget.dateOfBirthDisplay!.trim().isNotEmpty;

    if (isDobMode && !hasDob) {
      setState(() => _dobError = widget.strings.dobRequiredError);
      return;
    }
    if (_dobError != null) {
      setState(() => _dobError = null);
    }
    if (!formValid) return;

    final ageText = _ageController.text.trim();
    widget.onSaveAndBook(
      NewPatientFormData(
        mobile: _mobileController.text.trim(),
        genderId: _selectedGender,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        useDateOfBirth: isDobMode,
        age: isDobMode || ageText.isEmpty ? null : int.tryParse(ageText),
        dateOfBirth: isDobMode ? widget.dateOfBirthDisplay?.trim() : null,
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
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.s16,
              AppSpacing.pageMargin,
              AppSpacing.s32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _PatientFormCard(
                  icon: Icons.person_outline_rounded,
                  title: s.patientSectionTitle,
                  children: <Widget>[
                    AppPhoneField(
                      controller: _mobileController,
                      label: s.mobileLabel,
                      prefixText: s.mobilePrefix,
                      hintText: s.mobileHint,
                      isRequired: true,
                      enabled: enabled,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.compose(v, <String? Function(String?)>[
                            (val) => Validators.required(
                              val,
                              message: s.mobileRequiredError,
                            ),
                            (val) => Validators.nepaliMobile(
                              val,
                              allowEmpty: false,
                              message: s.mobileInvalidError,
                            ),
                          ]),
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
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
                        validator: (v) => Validators.required(
                          v,
                          message: s.firstNameRequiredError,
                        ),
                      ),
                      second: AppTextField(
                        controller: _lastNameController,
                        label: s.lastNameLabel,
                        hintText: s.lastNameHint,
                        enabled: enabled,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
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
                        if (!isDobMode)
                          AppTextField(
                            controller: _ageController,
                            label: s.ageLabel,
                            hintText: s.ageHint,
                            isRequired: true,
                            enabled: enabled,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: AppInputFormatters.digitsOnly(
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
                          )
                        else
                          AppDateFieldShell(
                            label: s.dobLabel,
                            valueText: widget.dateOfBirthDisplay,
                            hintText: s.dobHint,
                            isRequired: true,
                            enabled: enabled,
                            errorText: _dobError,
                            onTap: widget.onDateOfBirthTap ?? () {},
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
                      enabled: enabled,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.nepaliMobile(
                        v,
                        allowEmpty: true,
                        message: s.mobileInvalidError,
                      ),
                    ),
                    AppTextField(
                      controller: _emailController,
                      label: s.emailLabel,
                      hintText: s.emailHint,
                      enabled: enabled,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      validator: (v) => Validators.email(
                        v,
                        allowEmpty: true,
                        message: s.emailInvalidError,
                      ),
                    ),
                    AppDropdownField<String>(
                      label: s.provinceLabel,
                      hintText: s.dropdownPlaceholder,
                      enabled: enabled,
                      value: _selectedProvince,
                      options: widget.provinceOptions,
                      onChanged: (value) =>
                          setState(() => _selectedProvince = value),
                    ),
                    AppTextField(
                      controller: _districtController,
                      label: s.districtLabel,
                      hintText: s.districtHint,
                      isRequired: true,
                      enabled: enabled,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      validator: (v) => Validators.required(
                        v,
                        message: s.districtRequiredError,
                      ),
                    ),
                    AppTextField(
                      controller: _municipalityController,
                      label: s.municipalityLabel,
                      hintText: s.municipalityHint,
                      enabled: enabled,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                    ),
                    _ResponsivePair(
                      firstFlex: 1,
                      secondFlex: 2,
                      first: AppTextField(
                        controller: _wardController,
                        label: s.wardLabel,
                        hintText: s.wardHint,
                        enabled: enabled,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: AppInputFormatters.digitsOnly(
                          maxLength: 2,
                        ),
                      ),
                      second: AppTextField(
                        controller: _toleController,
                        label: s.toleLabel,
                        hintText: s.toleHint,
                        enabled: enabled,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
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
                        enabled: enabled,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      ),
                      second: AppTextField(
                        controller: _emergencyRelationController,
                        label: s.emergencyRelationLabel,
                        hintText: s.emergencyRelationHint,
                        enabled: enabled,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      ),
                    ),
                    AppPhoneField(
                      controller: _emergencyPhoneController,
                      label: s.emergencyPhoneLabel,
                      prefixText: s.mobilePrefix,
                      hintText: s.emergencyPhoneHint,
                      enabled: enabled,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.nepaliMobile(
                        v,
                        allowEmpty: true,
                        message: s.mobileInvalidError,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                _PatientFormCard(
                  icon: Icons.local_hospital_outlined,
                  title: s.clinicSectionTitle,
                  children: <Widget>[
                    AppDropdownField<String>(
                      label: s.physiotherapistLabel,
                      hintText: s.dropdownPlaceholder,
                      enabled: enabled,
                      value: _selectedPhysiotherapist,
                      options: widget.physiotherapistOptions,
                      onChanged: (value) =>
                          setState(() => _selectedPhysiotherapist = value),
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
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                AppExpandableSection(
                  title: s.otherDetailsTitle,
                  summary: 'Optional',
                  initiallyExpanded: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppTextField(
                        controller: _occupationController,
                        label: s.occupationLabel,
                        hintText: s.occupationHint,
                        enabled: enabled,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      AppTextField(
                        controller: _citizenshipController,
                        label: s.citizenshipLabel,
                        hintText: s.citizenshipHint,
                        enabled: enabled,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      _ResponsivePair(
                        first: AppDropdownField<String>(
                          label: s.bloodGroupLabel,
                          hintText: s.dropdownPlaceholder,
                          enabled: enabled,
                          value: _selectedBloodGroup,
                          options: widget.bloodGroupOptions,
                          onChanged: (value) =>
                              setState(() => _selectedBloodGroup = value),
                        ),
                        second: AppDropdownField<String>(
                          label: s.maritalStatusLabel,
                          hintText: s.dropdownPlaceholder,
                          enabled: enabled,
                          value: _selectedMaritalStatus,
                          options: widget.maritalStatusOptions,
                          onChanged: (value) =>
                              setState(() => _selectedMaritalStatus = value),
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
