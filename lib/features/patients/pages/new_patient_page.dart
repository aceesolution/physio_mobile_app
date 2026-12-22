import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/new_patient_models.dart';

/// New patient intake and registration form screen with sticky Cancel /
/// Save & Book Slot actions, field validation, and keyboard-safe scrolling.
class NewPatientPage extends StatefulWidget {
  /// Creates a [NewPatientPage].
  const NewPatientPage({
    required this.strings,
    required this.onSaveAndBook,
    this.onCancel,
    this.isSubmitting = false,
    this.banner,
    super.key,
  });

  /// Localized copy bundle.
  final NewPatientScreenStrings strings;

  /// Called with validated form data when the user taps Save & Book Slot.
  final ValueChanged<NewPatientFormData> onSaveAndBook;

  /// Called when Cancel is tapped; defaults to popping the current route.
  final VoidCallback? onCancel;

  /// Shows a blocking spinner and disables actions while submitting.
  final bool isSubmitting;

  /// Optional inline banner rendered directly below the app bar (e.g. error/offline).
  final Widget? banner;

  @override
  State<NewPatientPage> createState() => _NewPatientPageState();
}

class _NewPatientPageState extends State<NewPatientPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _municipalityController = TextEditingController();
  final _conditionController = TextEditingController();
  String _selectedGender = 'female';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _municipalityController.dispose();
    _conditionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ageText = _ageController.text.trim();
    widget.onSaveAndBook(
      NewPatientFormData(
        fullName: _nameController.text.trim(),
        age: ageText.isEmpty ? null : int.tryParse(ageText),
        genderId: _selectedGender,
        phone: _phoneController.text.trim(),
        municipality: _municipalityController.text.trim(),
        condition: _conditionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = widget.strings;

    return AppBlockingOverlay(
      isLoading: widget.isSubmitting,
      message: s.savingMessage,
      child: AppScaffold(
        usePagePadding: false,
        banner: widget.banner,
        appBar: AppAppBar(
          title: s.pageTitle,
          subtitle: s.pageSubtitle,
          toolbarHeight: 60,
        ),
        bottomActionBar: AppBottomActionBar(
          secondaryLabel: s.cancelLabel,
          isSecondaryEnabled: !widget.isSubmitting,
          onSecondary:
              widget.onCancel ?? () => Navigator.of(context).maybePop(),
          primaryLabel: s.saveAndBookLabel,
          isPrimaryLoading: widget.isSubmitting,
          isPrimaryEnabled: !widget.isSubmitting,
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
              AppSpacing.s24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FormSection(
                  title: s.basicDetailsTitle,
                  inCard: true,
                  children: <Widget>[
                    AppTextField(
                      controller: _nameController,
                      label: s.fullNameLabel,
                      hintText: s.fullNameHint,
                      isRequired: true,
                      enabled: !widget.isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                      validator: (v) => Validators.required(
                        v,
                        message: s.fullNameRequiredError,
                      ),
                    ),
                    AppTextField(
                      controller: _ageController,
                      label: s.ageLabel,
                      hintText: s.ageHint,
                      enabled: !widget.isSubmitting,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: AppInputFormatters.digitsOnly(
                        maxLength: 3,
                      ),
                      validator: (v) =>
                          Validators.ageRange(v, message: s.ageRangeError),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          s.genderLabel,
                          style: (textTheme.labelLarge ?? const TextStyle())
                              .copyWith(color: colors.textPrimary),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        AppSegmentedButton<String>(
                          enabled: !widget.isSubmitting,
                          selectedValue: _selectedGender,
                          onChanged: (value) =>
                              setState(() => _selectedGender = value),
                          options: <AppSegmentOption<String>>[
                            AppSegmentOption<String>(
                              value: 'female',
                              label: s.femaleLabel,
                            ),
                            AppSegmentOption<String>(
                              value: 'male',
                              label: s.maleLabel,
                            ),
                            AppSegmentOption<String>(
                              value: 'other',
                              label: s.otherGenderLabel,
                            ),
                          ],
                        ),
                      ],
                    ),
                    AppPhoneField(
                      controller: _phoneController,
                      label: s.phoneLabel,
                      prefixText: s.phonePrefix,
                      hintText: s.phoneHint,
                      enabled: !widget.isSubmitting,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.nepaliMobile(
                        v,
                        message: s.phoneInvalidError,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s20),
                FormSection(
                  title: s.addressSectionTitle,
                  inCard: true,
                  children: <Widget>[
                    AppTextField(
                      controller: _municipalityController,
                      label: s.municipalityLabel,
                      hintText: s.municipalityHint,
                      enabled: !widget.isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AppInputFormatters.noLeadingSpace()],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s20),
                FormSection(
                  title: s.reasonSectionTitle,
                  inCard: true,
                  children: <Widget>[
                    AppMultilineField(
                      controller: _conditionController,
                      label: s.conditionLabel,
                      hintText: s.conditionHint,
                      enabled: !widget.isSubmitting,
                      minLines: 2,
                      maxLines: 4,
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
