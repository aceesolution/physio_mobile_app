import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_api_service.dart';
import '../data/referrals_model.dart';

class ReferralDetailSheet extends StatefulWidget {
  const ReferralDetailSheet({
    required this.initial,
    required this.apiService,
    this.onStatusUpdated,
    super.key,
  });

  final ReferralModel initial;
  final ReferralsApiService apiService;
  final ValueChanged<ReferralModel>? onStatusUpdated;

  static Future<void> show(
    BuildContext context, {
    required ReferralModel initial,
    required ReferralsApiService apiService,
    ValueChanged<ReferralModel>? onStatusUpdated,
  }) {
    final title = initial.code.isNotEmpty
        ? '${initial.patientName} (${initial.code})'
        : initial.patientName;
    return AppBottomSheet.show<void>(
      context,
      title: title,
      showCloseButton: true,
      enableBlur: true,
      builder: (_) => ReferralDetailSheet(
        initial: initial,
        apiService: apiService,
        onStatusUpdated: onStatusUpdated,
      ),
    );
  }

  @override
  State<ReferralDetailSheet> createState() => _ReferralDetailSheetState();
}

class _ReferralDetailSheetState extends State<ReferralDetailSheet> {
  static const List<({String value, String label})> _kStatusChoices =
      <({String value, String label})>[
        (value: 'sent', label: 'Referred'),
        (value: 'booked', label: 'Booked'),
        (value: 'in_treatment', label: 'In treatment'),
        (value: 'discharged', label: 'Discharged'),
        (value: 'dropped', label: 'Dropped'),
      ];

  late ReferralModel _detail;
  bool? _shared;
  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _detail = widget.initial;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final fetched = await widget.apiService.fetchReferralDetail(_detail.id);
      if (!mounted) return;
      setState(() {
        _detail = fetched;
        _shared = fetched.shared;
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
        _errorMessage = 'Could not load latest referral details.';
      });
    }
  }

  Future<void> _setStatus(String status) async {
    if (_isUpdating) return;
    setState(() {
      _isUpdating = true;
      _errorMessage = null;
    });

    try {
      final updated = await widget.apiService.updateReferralStatus(
        id: _detail.id,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        _detail = updated;
        _isUpdating = false;
      });
      widget.onStatusUpdated?.call(updated);
      AppSnackbar.success(
        context,
        message: 'Status updated to ${updated.displayStatus}.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isUpdating = false;
        _errorMessage = 'Unable to update referral status.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final currentStatus = _detail.status.trim().toLowerCase();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              StatusBadge(
                label: _detail.displayStatus,
                tone: _detail.statusTone,
              ),
              if (_isLoading) ...<Widget>[
                const SizedBox(width: AppSpacing.s12),
                SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.brandPrimary,
                  ),
                ),
              ],
            ],
          ),
          const AppGap.s12(),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: KeyValueList(
              items: <KeyValueItem>[
                if (_detail.code.isNotEmpty)
                  KeyValueItem(label: 'Code', value: _detail.code),
                if (_detail.doctorName.isNotEmpty)
                  KeyValueItem(label: 'Doctor', value: _detail.doctorName),
                if (_detail.phone.isNotEmpty)
                  KeyValueItem(label: 'Phone', value: _detail.phone),
                if (_detail.age != null || _detail.gender.isNotEmpty)
                  KeyValueItem(
                    label: 'Age / Gender',
                    value: <String>[
                      if (_detail.age != null) '${_detail.age}',
                      if (_detail.gender.isNotEmpty) _detail.gender,
                    ].join(' · '),
                  ),
                if (_detail.patientLabel.isNotEmpty)
                  KeyValueItem(
                    label: 'Linked patient',
                    value: _detail.patientLabel,
                  ),
                if (_detail.diagnosis.isNotEmpty)
                  KeyValueItem(label: 'Diagnosis', value: _detail.diagnosis),
                if (_detail.precautions.isNotEmpty)
                  KeyValueItem(
                    label: 'Precautions',
                    value: _detail.precautions,
                  ),
                if (_detail.urgencyLabel.isNotEmpty)
                  KeyValueItem(label: 'Urgency', value: _detail.urgencyLabel),
                if (_detail.dateBs.isNotEmpty)
                  KeyValueItem(label: 'Date (BS)', value: _detail.dateBs),
                if (_detail.source.isNotEmpty)
                  KeyValueItem(label: 'Source', value: _detail.source),
                if (_detail.preferredBranchName.isNotEmpty)
                  KeyValueItem(
                    label: 'Branch',
                    value: _detail.preferredBranchName,
                  ),
                if (_detail.preferredPhysioName.isNotEmpty)
                  KeyValueItem(
                    label: 'Physio',
                    value: _detail.preferredPhysioName,
                  ),
                if (_detail.qrToken.isNotEmpty)
                  KeyValueItem(label: 'QR token', value: _detail.qrToken),
                if (_shared != null)
                  KeyValueItem(
                    label: 'Progress shared',
                    value: _shared! ? 'Yes' : 'No',
                  ),
              ],
            ),
          ),
          if (_detail.notes.isNotEmpty) ...<Widget>[
            const AppGap.s12(),
            AppBanner(title: _detail.notes, tone: StatusTone.neutral),
          ],
          if (_errorMessage != null) ...<Widget>[
            const AppGap.s12(),
            AppBanner(title: _errorMessage!, tone: StatusTone.danger),
          ],
          const AppGap.s16(),
          Text(
            'UPDATE STATUS',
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
            children: _kStatusChoices
                .map((choice) {
                  final isCurrent = choice.value == currentStatus;
                  return AppButton(
                    label: choice.label,
                    variant: isCurrent
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    onPressed: _isUpdating || isCurrent
                        ? null
                        : () => _setStatus(choice.value),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}
