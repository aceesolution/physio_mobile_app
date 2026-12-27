import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_detail_model.dart';
import '../data/patient_details_models.dart';
import '../data/patients_api_service.dart';
import '../pages/patient_details_page.dart';

class PatientDetailsHost extends StatefulWidget {
  const PatientDetailsHost({
    required this.patientId,
    this.apiService,
    this.onBookNextSession,
    super.key,
  });

  final String patientId;
  final PatientsApiService? apiService;
  final ValueChanged<PatientDetailModel>? onBookNextSession;

  @override
  State<PatientDetailsHost> createState() => _PatientDetailsHostState();
}

class _PatientDetailsHostState extends State<PatientDetailsHost> {
  static const _strings = PatientDetailsScreenStrings(
    pageTitle: 'Patient',
    callLabel: 'Call',
    tabOverview: 'Overview',
    tabSessions: 'Sessions',
    tabAssessments: 'Assessments',
    tabBilling: 'Billing',
    todayVisitTitle: "Today's visit",
    bookNextSessionLabel: 'Book Next Session',
    emptyTabTitle: 'No records yet',
    emptyTabMessage: 'Entries for this tab will appear here.',
    errorTitle: 'Could not load patient',
    errorRetryLabel: 'Retry',
    moreTooltip: 'More options',
  );

  late final PatientsApiService _apiService;
  PatientDetailModel? _detail;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PatientsApiService();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _apiService.fetchPatientDetail(widget.patientId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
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
        _errorMessage = 'Unable to load patient details. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final profile = detail == null
        ? null
        : PatientDetailsProfile(
            id: detail.id,
            name: detail.fullName,
            patientCode: detail.patientCode,
            ageGenderLabel: detail.ageGenderLabel,
            statusLabel: detail.tags.isNotEmpty
                ? detail.tags.first
                : 'Registered',
            statusTone: detail.tags.isNotEmpty
                ? StatusTone.info
                : StatusTone.neutral,
            statusIcon: detail.tags.isNotEmpty
                ? Icons.local_offer_outlined
                : Icons.how_to_reg_outlined,
          );

    return PatientDetailsPage(
      strings: _strings,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadDetail,
      profile: profile,
      overviewTab: detail == null ? null : _DetailOverview(detail: detail),
      onCall: detail != null && detail.phone.isNotEmpty
          ? () => AppSnackbar.info(context, message: 'Call ${detail.phone}')
          : null,
      onBookNextSession: detail != null && widget.onBookNextSession != null
          ? () => widget.onBookNextSession!(detail)
          : null,
    );
  }
}

class _DetailOverview extends StatelessWidget {
  const _DetailOverview({required this.detail});

  final PatientDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionCard(
            title: 'Contact & address',
            rows: <Widget>[
              InfoRow(
                label: 'Phone',
                value: detail.phone.isEmpty ? 'Not provided' : detail.phone,
                enableCopy: detail.phone.isNotEmpty,
                copiedMessage: 'Copied',
              ),
              if (detail.altPhone.isNotEmpty)
                InfoRow(
                  label: 'Alternate phone',
                  value: detail.altPhone,
                  enableCopy: true,
                  copiedMessage: 'Copied',
                ),
              if (detail.email.isNotEmpty)
                InfoRow(
                  label: 'Email',
                  value: detail.email,
                  enableCopy: true,
                  copiedMessage: 'Copied',
                ),
              if (detail.dob != null && detail.dob!.isNotEmpty)
                InfoRow(label: 'Date of birth', value: detail.dob!),
              if (detail.fullAddress.isNotEmpty)
                InfoRow(label: 'Address', value: detail.fullAddress),
            ],
          ),
          if (detail.emergencyName.isNotEmpty ||
              detail.emergencyPhone.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            _SectionCard(
              title: 'Emergency contact',
              rows: <Widget>[
                if (detail.emergencyName.isNotEmpty)
                  InfoRow(label: 'Name', value: detail.emergencyName),
                if (detail.emergencyRelation.isNotEmpty)
                  InfoRow(label: 'Relation', value: detail.emergencyRelation),
                if (detail.emergencyPhone.isNotEmpty)
                  InfoRow(
                    label: 'Phone',
                    value: detail.emergencyPhone,
                    enableCopy: true,
                    copiedMessage: 'Copied',
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          _SectionCard(
            title: 'Clinic',
            rows: <Widget>[
              if (detail.branchName.isNotEmpty)
                InfoRow(label: 'Branch', value: detail.branchName),
              if (detail.assignedPhysioName.isNotEmpty)
                InfoRow(
                  label: 'Assigned physio',
                  value: detail.assignedPhysioName,
                ),
              if (detail.referredSource.isNotEmpty)
                InfoRow(label: 'Referred source', value: detail.referredSource),
              if (detail.referringDoctorName.isNotEmpty)
                InfoRow(
                  label: 'Referring doctor',
                  value: detail.referringDoctorName,
                ),
              if (detail.registeredBs.isNotEmpty ||
                  detail.registeredOn.isNotEmpty)
                InfoRow(
                  label: 'Registered',
                  valueWidget: DualDateText(
                    bsDate: detail.registeredBs.isNotEmpty
                        ? detail.registeredBs
                        : detail.registeredOn,
                    adDate:
                        detail.registeredBs.isNotEmpty &&
                            detail.registeredOn.isNotEmpty
                        ? detail.registeredOn
                        : null,
                    layout: DualDateLayout.inline,
                  ),
                ),
            ],
          ),
          if (detail.occupation.isNotEmpty ||
              detail.citizenshipNo.isNotEmpty ||
              detail.bloodGroup.isNotEmpty ||
              detail.maritalStatus.isNotEmpty ||
              detail.notes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            _SectionCard(
              title: 'Other details',
              rows: <Widget>[
                if (detail.occupation.isNotEmpty)
                  InfoRow(label: 'Occupation', value: detail.occupation),
                if (detail.citizenshipNo.isNotEmpty)
                  InfoRow(
                    label: 'Citizenship no.',
                    value: detail.citizenshipNo,
                  ),
                if (detail.bloodGroup.isNotEmpty)
                  InfoRow(label: 'Blood group', value: detail.bloodGroup),
                if (detail.maritalStatus.isNotEmpty)
                  InfoRow(label: 'Marital status', value: detail.maritalStatus),
                if (detail.notes.isNotEmpty)
                  InfoRow(label: 'Notes', value: detail.notes),
              ],
            ),
          ],
          if (detail.consents.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            _SectionCard(
              title: 'Consent',
              rows: detail.consents.map((consent) {
                return Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        consent.displayLabel,
                        style: (textTheme.bodyMedium ?? const TextStyle())
                            .copyWith(color: colors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    StatusBadge(
                      label: consent.given ? 'Given' : 'No',
                      tone: consent.given
                          ? StatusTone.success
                          : StatusTone.neutral,
                      icon: consent.given
                          ? Icons.check_circle_outline_rounded
                          : Icons.remove_circle_outline_rounded,
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      header: Text(
        title,
        style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(rows.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < rows.length - 1 ? AppSpacing.s12 : 0,
            ),
            child: rows[index],
          );
        }),
      ),
    );
  }
}
