import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_api_service.dart';
import '../data/referrals_model.dart';

class DoctorFormSheet extends StatefulWidget {
  const DoctorFormSheet({
    required this.apiService,
    this.initialDoctor,
    super.key,
  });

  final ReferralsApiService apiService;
  final ReferralDoctorModel? initialDoctor;

  static Future<ReferralDoctorModel?> show(
    BuildContext context, {
    required ReferralsApiService apiService,
    ReferralDoctorModel? initialDoctor,
  }) {
    final isEditing = initialDoctor != null;
    return AppBottomSheet.show<ReferralDoctorModel>(
      context,
      title: isEditing ? 'Edit doctor' : 'Add doctor',
      showCloseButton: true,
      builder: (_) => DoctorFormSheet(
        apiService: apiService,
        initialDoctor: initialDoctor,
      ),
    );
  }

  @override
  State<DoctorFormSheet> createState() => _DoctorFormSheetState();
}

class _DoctorFormSheetState extends State<DoctorFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _nmcController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _qualificationController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _notesController = TextEditingController();

  bool _notifyEmail = true;
  bool _notifySms = true;
  bool _submitting = false;
  bool _disabling = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialDoctor != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialDoctor;
    if (existing != null) {
      _nameController.text = existing.name;
      _phoneController.text = existing.phone;
      _emailController.text = existing.email;
      _nmcController.text = existing.nmcNumber;
      _specialtyController.text = existing.specialty;
      _qualificationController.text = existing.qualification;
      _hospitalController.text = existing.hospital;
      _notesController.text = existing.notes;
      _notifyEmail = existing.notifyEmail;
      _notifySms = existing.notifySms;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nmcController.dispose();
    _specialtyController.dispose();
    _qualificationController.dispose();
    _hospitalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    context.hideKeyboard();
    if (_submitting || _disabling) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final existing = widget.initialDoctor;
      final saved = existing != null
          ? await widget.apiService.updateDoctor(
              id: existing.id,
              name: _nameController.text,
              phone: _phoneController.text,
              email: _emailController.text,
              nmcNumber: _nmcController.text,
              specialty: _specialtyController.text,
              qualification: _qualificationController.text,
              hospital: _hospitalController.text,
              notifyEmail: _notifyEmail,
              notifySms: _notifySms,
              notes: _notesController.text,
            )
          : await widget.apiService.createDoctor(
              name: _nameController.text,
              phone: _phoneController.text,
              email: _emailController.text,
              nmcNumber: _nmcController.text,
              specialty: _specialtyController.text,
              qualification: _qualificationController.text,
              hospital: _hospitalController.text,
              notifyEmail: _notifyEmail,
              notifySms: _notifySms,
              notes: _notesController.text,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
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
        _errorMessage = _isEditing
            ? 'Unable to update doctor.'
            : 'Unable to add doctor.';
      });
    }
  }

  Future<void> _handleDisable() async {
    final existing = widget.initialDoctor;
    if (existing == null || _submitting || _disabling) return;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Disable doctor',
      message:
          'Disable "${existing.name}"? They will no longer be able to access the doctor portal.',
      confirmLabel: 'Disable',
      cancelLabel: 'Cancel',
      icon: Icons.block_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _disabling = true;
      _errorMessage = null;
    });

    try {
      final disabled = await widget.apiService.disableDoctor(existing.id);
      if (!mounted) return;
      Navigator.of(context).pop(disabled);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _disabling = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _disabling = false;
        _errorMessage = 'Unable to disable doctor.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final enabled = !_submitting && !_disabling;
    final canDisable =
        _isEditing && !(widget.initialDoctor?.isDisabled ?? true);

    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (_isEditing) ...<Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(
                  label: widget.initialDoctor!.displayStatus,
                  tone: widget.initialDoctor!.statusTone,
                ),
              ),
              const AppGap.s12(),
            ],
            _TwoCol(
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
            _TwoCol(
              first: AppTextField(
                controller: _phoneController,
                label: 'Phone',
                hintText: 'Phone number',
                enabled: enabled,
                keyboardType: TextInputType.phone,
              ),
              second: AppTextField(
                controller: _emailController,
                label: 'Email',
                hintText: 'doctor@email.com',
                enabled: enabled,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            const AppGap.s12(),
            _TwoCol(
              first: AppTextField(
                controller: _specialtyController,
                label: 'Specialty',
                hintText: 'Specialty',
                enabled: enabled,
              ),
              second: AppTextField(
                controller: _qualificationController,
                label: 'Qualification',
                hintText: 'Qualification',
                enabled: enabled,
              ),
            ),
            const AppGap.s12(),
            AppTextField(
              controller: _hospitalController,
              label: 'Hospital / clinic',
              hintText: 'Hospital or clinic',
              enabled: enabled,
            ),
            const AppGap.s12(),
            AppSwitchTile(
              title: 'Email notifications',
              value: _notifyEmail,
              enabled: enabled,
              onChanged: (v) => setState(() => _notifyEmail = v),
            ),
            AppSwitchTile(
              title: 'SMS notifications',
              value: _notifySms,
              enabled: enabled,
              onChanged: (v) => setState(() => _notifySms = v),
            ),
            const AppGap.s12(),
            AppMultilineField(
              controller: _notesController,
              label: 'Notes',
              hintText: 'Notes',
              enabled: enabled,
              minLines: 2,
              maxLines: 4,
              showCounter: false,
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
              label: _submitting
                  ? 'Saving...'
                  : (_isEditing ? 'Save changes' : 'Add doctor'),
              isFullWidth: true,
              onPressed: enabled ? _submit : null,
            ),
            if (canDisable) ...<Widget>[
              const AppGap.s8(),
              AppButton(
                label: _disabling ? 'Disabling...' : 'Disable doctor',
                variant: AppButtonVariant.dangerOutline,
                leadingIcon: Icons.block_rounded,
                isFullWidth: true,
                onPressed: enabled ? _handleDisable : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TwoCol extends StatelessWidget {
  const _TwoCol({required this.first, required this.second});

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
