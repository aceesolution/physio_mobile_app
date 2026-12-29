import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';

class ClinicDetailsTab extends StatefulWidget {
  const ClinicDetailsTab({
    this.initialClinicName = '',
    this.initialPhone = '',
    this.initialEmail = '',
    this.initialAddress = '',
    this.initialPanNumber = '',
    this.clinicNameLabel = 'Clinic name',
    this.clinicNameHint = 'Enter clinic name',
    this.clinicNameRequiredError = 'Please enter clinic name.',
    this.phoneLabel = 'Phone',
    this.phonePrefix = '+977',
    this.phoneHint = '98XXXXXXXX',
    this.phoneInvalidError =
        'Enter a valid 10-digit mobile number starting with 9',
    this.emailLabel = 'Email',
    this.emailHint = 'clinic@email.com',
    this.emailInvalidError = 'Please enter a valid email address.',
    this.addressLabel = 'Address',
    this.addressHint = 'Enter clinic address',
    this.panLabel = 'PAN number',
    this.panHint = '9-digit PAN number',
    this.panInvalidError = 'Enter a valid 9-digit PAN number.',
    this.saveLabel = 'Save changes',
    this.isSaving = false,
    this.onSave,
    super.key,
  });

  final String initialClinicName;
  final String initialPhone;
  final String initialEmail;
  final String initialAddress;
  final String initialPanNumber;
  final String clinicNameLabel;
  final String clinicNameHint;
  final String clinicNameRequiredError;
  final String phoneLabel;
  final String phonePrefix;
  final String phoneHint;
  final String phoneInvalidError;
  final String emailLabel;
  final String emailHint;
  final String emailInvalidError;
  final String addressLabel;
  final String addressHint;
  final String panLabel;
  final String panHint;
  final String panInvalidError;
  final String saveLabel;
  final bool isSaving;
  final void Function(Map<String, String> values)? onSave;

  @override
  State<ClinicDetailsTab> createState() => _ClinicDetailsTabState();
}

class _ClinicDetailsTabState extends State<ClinicDetailsTab> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _panController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialClinicName);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _emailController = TextEditingController(text: widget.initialEmail);
    _addressController = TextEditingController(text: widget.initialAddress);
    _panController = TextEditingController(text: widget.initialPanNumber);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _panController.dispose();
    super.dispose();
  }

  void _handleSave() {
    context.hideKeyboard();
    if (widget.isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSave?.call(<String, String>{
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'pan': _panController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isSaving;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s32,
      ),
      child: Form(
        key: _formKey,
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(
                controller: _nameController,
                label: widget.clinicNameLabel,
                hintText: widget.clinicNameHint,
                isRequired: true,
                enabled: enabled,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(
                  Icons.local_hospital_outlined,
                  size: AppSpacing.iconMd,
                ),
                inputFormatters: [AppInputFormatters.noLeadingSpace()],
                validator: (v) => Validators.required(
                  v,
                  message: widget.clinicNameRequiredError,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPhoneField(
                controller: _phoneController,
                label: widget.phoneLabel,
                prefixText: widget.phonePrefix,
                hintText: widget.phoneHint,
                enabled: enabled,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.nepaliMobile(
                  v,
                  allowEmpty: true,
                  message: widget.phoneInvalidError,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                controller: _emailController,
                label: widget.emailLabel,
                hintText: widget.emailHint,
                enabled: enabled,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(
                  Icons.mail_outline_rounded,
                  size: AppSpacing.iconMd,
                ),
                inputFormatters: [AppInputFormatters.noLeadingSpace()],
                validator: (v) => Validators.email(
                  v,
                  allowEmpty: true,
                  message: widget.emailInvalidError,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppMultilineField(
                controller: _addressController,
                label: widget.addressLabel,
                hintText: widget.addressHint,
                enabled: enabled,
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                controller: _panController,
                label: widget.panLabel,
                hintText: widget.panHint,
                enabled: enabled,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                prefixIcon: const Icon(
                  Icons.badge_outlined,
                  size: AppSpacing.iconMd,
                ),
                inputFormatters: AppInputFormatters.digitsOnly(maxLength: 9),
                validator: (v) => Validators.panNumber(
                  v,
                  allowEmpty: true,
                  message: widget.panInvalidError,
                ),
                onSubmitted: (_) => _handleSave(),
              ),
              const SizedBox(height: AppSpacing.s20),
              AppButton(
                label: widget.saveLabel,
                variant: AppButtonVariant.primary,
                isFullWidth: true,
                isLoading: widget.isSaving,
                onPressed: enabled ? _handleSave : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
