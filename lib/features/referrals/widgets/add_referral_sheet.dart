import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_api_service.dart';
import '../data/referrals_view_models.dart';

class AddReferralSheet extends StatefulWidget {
  const AddReferralSheet({
    this.doctors = const <ReferralDoctorItem>[],
    this.genderOptions = const <AppDropdownOption<String>>[],
    this.apiService,
    this.onCreateDoctorPortal,
    this.onSubmit,
    this.isSubmitting = false,
    super.key,
  });

  final List<ReferralDoctorItem> doctors;
  final List<AppDropdownOption<String>> genderOptions;
  final ReferralsApiService? apiService;
  final VoidCallback? onCreateDoctorPortal;
  final ValueChanged<AddReferralFormData>? onSubmit;
  final bool isSubmitting;

  static Future<AddReferralFormData?> show(
    BuildContext context, {
    List<ReferralDoctorItem> doctors = const <ReferralDoctorItem>[],
    List<AppDropdownOption<String>> genderOptions =
        const <AppDropdownOption<String>>[],
    ReferralsApiService? apiService,
    VoidCallback? onCreateDoctorPortal,
  }) {
    return AppBottomSheet.show<AddReferralFormData>(
      context,
      title: 'Add a referral',
      showCloseButton: true,
      builder: (sheetContext) => AddReferralSheet(
        doctors: doctors,
        genderOptions: genderOptions,
        apiService: apiService,
        onCreateDoctorPortal: onCreateDoctorPortal != null
            ? () {
                Navigator.of(sheetContext).pop();
                onCreateDoctorPortal();
              }
            : null,
        onSubmit: (data) => Navigator.of(sheetContext).pop(data),
      ),
    );
  }

  @override
  State<AddReferralSheet> createState() => _AddReferralSheetState();
}

class _AddReferralSheetState extends State<AddReferralSheet> {
  final TextEditingController _doctorSearchController = TextEditingController();
  final TextEditingController _patientNameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _diagnosisController = TextEditingController();
  final TextEditingController _precautionsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(
    duration: const Duration(milliseconds: 280),
  );

  List<ReferralDoctorItem> _remoteDoctors = const <ReferralDoctorItem>[];
  bool _isLoadingDoctors = false;
  String? _doctorsError;
  int _doctorRequestId = 0;

  String? _selectedDoctorId;
  String? _selectedGender;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    if (widget.apiService != null) {
      _loadRemoteDoctors();
    }
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _doctorSearchController.dispose();
    _patientNameController.dispose();
    _mobileController.dispose();
    _ageController.dispose();
    _diagnosisController.dispose();
    _precautionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadRemoteDoctors({String? query}) async {
    final api = widget.apiService;
    if (api == null) return;
    final requestId = ++_doctorRequestId;
    if (mounted) {
      setState(() {
        _isLoadingDoctors = true;
        _doctorsError = null;
      });
    }
    try {
      final choices = await api.fetchDoctorChoices(q: query);
      if (!mounted || requestId != _doctorRequestId) return;
      setState(() {
        _remoteDoctors = choices
            .map(
              (c) => ReferralDoctorItem(
                id: c.id,
                name: c.name,
                nmcNumber: c.nmcNumber,
                specialty: c.specialty,
                hospital: c.hospital,
              ),
            )
            .toList(growable: false);
        _isLoadingDoctors = false;
        _doctorsError = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _doctorRequestId) return;
      setState(() {
        _isLoadingDoctors = false;
        _doctorsError = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _doctorRequestId) return;
      setState(() {
        _isLoadingDoctors = false;
        _doctorsError = 'Unable to load doctors.';
      });
    }
  }

  List<ReferralDoctorItem> get _filteredDoctors {
    if (widget.apiService != null) return _remoteDoctors;
    final query = _doctorSearchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.doctors;
    return widget.doctors
        .where((doctor) {
          return doctor.name.toLowerCase().contains(query) ||
              doctor.hospital.toLowerCase().contains(query) ||
              doctor.nmcNumber.toLowerCase().contains(query);
        })
        .toList(growable: false);
  }

  void _handleSubmit() {
    final patientName = _patientNameController.text.trim();
    if (patientName.isEmpty) {
      setState(() => _nameError = 'Please enter patient name.');
      return;
    }

    setState(() => _nameError = null);
    final data = AddReferralFormData(
      doctorId: _selectedDoctorId,
      patientName: patientName,
      mobile: _mobileController.text.trim(),
      age: int.tryParse(_ageController.text.trim()),
      gender: _selectedGender,
      diagnosis: _diagnosisController.text.trim(),
      precautions: _precautionsController.text.trim(),
      notes: _notesController.text.trim(),
    );
    widget.onSubmit?.call(data);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final enabled = !widget.isSubmitting;
    final filteredDoctors = _filteredDoctors;

    final validGender =
        _selectedGender != null &&
            widget.genderOptions.any((o) => o.value == _selectedGender)
        ? _selectedGender
        : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppTextField(
            controller: _doctorSearchController,
            label: 'Referring doctor',
            hintText: "Type the doctor's name, hospital or NMC number",
            enabled: enabled,
            onChanged: (value) {
              if (widget.apiService != null) {
                _searchDebouncer.run(() => _loadRemoteDoctors(query: value));
              } else {
                setState(() {});
              }
            },
          ),
          const AppGap.s8(),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              color: colors.canvas,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (_isLoadingDoctors)
                  const SkeletonBox(width: double.infinity, height: 36)
                else if (_doctorsError != null)
                  Text(
                    _doctorsError!,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.danger.text,
                    ),
                  )
                else if (filteredDoctors.isEmpty)
                  Text(
                    (widget.apiService != null
                            ? _doctorSearchController.text.trim().isEmpty
                            : widget.doctors.isEmpty)
                        ? 'No doctors yet.'
                        : 'No matching doctors.',
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  )
                else
                  ...List<Widget>.generate(filteredDoctors.length, (index) {
                    final doctor = filteredDoctors[index];
                    final isSelected = doctor.id == _selectedDoctorId;
                    return InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: enabled
                          ? () => setState(() {
                              _selectedDoctorId = doctor.id;
                              _doctorSearchController.text = doctor.name;
                            })
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                          vertical: AppSpacing.s8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.info.fill
                              : colors.surface.withValues(alpha: 0.0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    doctor.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        (textTheme.bodyMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                  ),
                                  if (doctor.hospital.isNotEmpty ||
                                      doctor.nmcNumber.isNotEmpty)
                                    Text(
                                      <String>[
                                        if (doctor.hospital.isNotEmpty)
                                          doctor.hospital,
                                        if (doctor.nmcNumber.isNotEmpty)
                                          'NMC ${doctor.nmcNumber}',
                                      ].join(' · '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.textSecondary,
                                              ),
                                    ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: colors.brandPrimary,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                const AppGap.s8(),
                AppButton(
                  label: 'Create a new doctor portal',
                  leadingIcon: Icons.add_rounded,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.compact,
                  isFullWidth: true,
                  onPressed: enabled ? widget.onCreateDoctorPortal : null,
                ),
              ],
            ),
          ),
          const AppGap.s16(),
          _ResponsiveTwoColumn(
            first: AppTextField(
              controller: _patientNameController,
              label: 'Patient name',
              hintText: 'Patient name',
              isRequired: true,
              enabled: enabled,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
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
          _ResponsiveTwoColumn(
            first: AppTextField(
              controller: _ageController,
              label: 'Age',
              hintText: 'Years',
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
            second: AppDropdownField<String>(
              label: 'Gender',
              hintText: '—',
              enabled: enabled && widget.genderOptions.isNotEmpty,
              value: validGender,
              options: widget.genderOptions,
              onChanged: (value) => setState(() => _selectedGender = value),
            ),
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _diagnosisController,
            label: 'Diagnosis',
            hintText: 'Diagnosis',
            enabled: enabled,
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _precautionsController,
            label: 'Precautions',
            hintText: 'Precautions',
            enabled: enabled,
          ),
          const AppGap.s12(),
          AppMultilineField(
            controller: _notesController,
            label: 'Notes',
            hintText: 'Additional notes',
            enabled: enabled,
            minLines: 3,
            maxLines: 5,
            showCounter: false,
          ),
          const AppGap.s20(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 250 || textScale > 1.25;
              final cancelBtn = AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: enabled ? () => Navigator.of(context).pop() : null,
              );
              final submitBtn = AppButton(
                label: widget.isSubmitting ? 'Saving...' : 'Add referral',
                isFullWidth: true,
                onPressed: enabled ? _handleSubmit : null,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[submitBtn, const AppGap.s8(), cancelBtn],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: cancelBtn),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: submitBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ResponsiveTwoColumn extends StatelessWidget {
  const _ResponsiveTwoColumn({required this.first, required this.second});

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
