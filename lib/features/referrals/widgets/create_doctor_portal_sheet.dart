import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';

class CreateDoctorPortalSheet extends StatefulWidget {
  const CreateDoctorPortalSheet({
    this.onGeneratePassword,
    this.onSubmit,
    this.isSubmitting = false,
    super.key,
  });

  /// Optional callback invoked when the user taps `New password`.
  final String Function()? onGeneratePassword;
  final ValueChanged<CreateDoctorPortalFormData>? onSubmit;
  final bool isSubmitting;

  static Future<CreateDoctorPortalFormData?> show(
    BuildContext context, {
    String Function()? onGeneratePassword,
  }) {
    return AppBottomSheet.show<CreateDoctorPortalFormData>(
      context,
      title: 'Create a doctor portal',
      showCloseButton: true,
      builder: (sheetContext) => CreateDoctorPortalSheet(
        onGeneratePassword: onGeneratePassword,
        onSubmit: (data) => Navigator.of(sheetContext).pop(data),
      ),
    );
  }

  @override
  State<CreateDoctorPortalSheet> createState() =>
      _CreateDoctorPortalSheetState();
}

class _CreateDoctorPortalSheetState extends State<CreateDoctorPortalSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nmcController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _nmcController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _specialtyController.dispose();
    _hospitalController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleGeneratePassword() {
    final generated = widget.onGeneratePassword?.call();
    if (generated == null || generated.isEmpty) return;
    setState(() => _passwordController.text = generated);
  }

  void _handleSubmit() {
    context.hideKeyboard();
    if (widget.isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.onSubmit?.call(
      CreateDoctorPortalFormData(
        name: _nameController.text.trim(),
        nmcNumber: _nmcController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
        specialty: _specialtyController.text.trim(),
        hospital: _hospitalController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final enabled = !widget.isSubmitting;

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'The doctor logs in at /doctor with their email and the password you set here. Hand both over yourself; you can reset the password any time.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
            const AppGap.s16(),
            _PortalTwoColumn(
              first: AppTextField(
                controller: _nameController,
                label: 'Name',
                hintText: 'Doctor name',
                isRequired: true,
                enabled: enabled,
                textCapitalization: TextCapitalization.words,
                validator: (value) => Validators.required(
                  value,
                  message: 'Please enter doctor name.',
                ),
              ),
              second: AppTextField(
                controller: _nmcController,
                label: 'NMC number',
                hintText: 'NMC number',
                enabled: enabled,
              ),
            ),
            const AppGap.s12(),
            _PortalTwoColumn(
              first: AppTextField(
                controller: _emailController,
                label: 'Email (login ID)',
                hintText: 'doctor@email.com',
                isRequired: true,
                enabled: enabled,
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    Validators.compose(value, <String? Function(String?)>[
                      (v) => Validators.required(
                        v,
                        message: 'Please enter email address.',
                      ),
                      (v) => Validators.email(
                        v,
                        allowEmpty: false,
                        message: 'Please enter a valid email address.',
                      ),
                    ]),
              ),
              second: AppTextField(
                controller: _mobileController,
                label: 'Mobile',
                hintText: 'Mobile number',
                enabled: enabled,
                keyboardType: TextInputType.phone,
              ),
            ),
            const AppGap.s12(),
            _PortalTwoColumn(
              first: AppTextField(
                controller: _specialtyController,
                label: 'Specialty',
                hintText: 'Specialty',
                enabled: enabled,
              ),
              second: AppTextField(
                controller: _hospitalController,
                label: 'Hospital / clinic',
                hintText: 'Hospital or clinic',
                enabled: enabled,
              ),
            ),
            const AppGap.s12(),
            AppPasswordField(
              controller: _passwordController,
              label: 'Password',
              hintText: 'Minimum 8 characters',
              helperText: 'At least 8 characters. Write it down before saving.',
              isRequired: true,
              enabled: enabled,
              validator: (value) =>
                  Validators.compose(value, <String? Function(String?)>[
                    (v) => Validators.required(
                      v,
                      message: 'Please enter a password.',
                    ),
                    (v) => (v != null && v.length < 8)
                        ? 'Password must be at least 8 characters.'
                        : null,
                  ]),
            ),
            if (widget.onGeneratePassword != null) ...<Widget>[
              const AppGap.s8(),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: 'New password',
                  leadingIcon: Icons.refresh_rounded,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.compact,
                  onPressed: enabled ? _handleGeneratePassword : null,
                ),
              ),
            ],
            const AppGap.s12(),
            Text(
              "No email is sent for now. Once the clinic's email is set up, doctors can also log in with an emailed code.",
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
                height: 1.4,
              ),
            ),
            const AppGap.s20(),
            AppButton(
              label: widget.isSubmitting ? 'Creating...' : 'Create portal',
              isFullWidth: true,
              onPressed: enabled ? _handleSubmit : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PortalTwoColumn extends StatelessWidget {
  const _PortalTwoColumn({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 300 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[first, const AppGap.s12(), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: first),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}
