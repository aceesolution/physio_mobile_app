import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_view_models.dart';

class ReferralsSharingTab extends StatefulWidget {
  const ReferralsSharingTab({
    required this.onRefresh,
    this.settings,
    this.smsLanguageOptions = const <AppDropdownOption<String>>[],
    this.smsTemplates = defaultSmsTemplateGroups,
    this.isSavingSettings = false,
    this.onSaveSharingSettings,
    this.onSaveSmsTemplate,
    super.key,
  });

  /// Default UI structure matching the four SMS wording sections (empty body
  /// strings — zero hardcoded message text; populate via [smsTemplates] once
  /// connected to the backend API).
  static const List<ReferralSmsTemplateGroup> defaultSmsTemplateGroups =
      <ReferralSmsTemplateGroup>[
        ReferralSmsTemplateGroup(
          id: 'red_flag',
          title: 'Doctor: red flag / referred back',
          tokensHint:
              'You can use: {doctor_name} {patient_name} {clinic_name} {status} {link}',
          variants: <ReferralSmsTemplateVariant>[
            ReferralSmsTemplateVariant(
              id: 'en',
              languageLabel: 'English',
              body: '',
            ),
            ReferralSmsTemplateVariant(
              id: 'ne',
              languageLabel: 'Nepali',
              body: '',
            ),
          ],
        ),
        ReferralSmsTemplateGroup(
          id: 'festival_greeting',
          title: 'Doctor: festival greeting',
          tokensHint: 'You can use: {doctor_name} {clinic_name} {festival}',
          variants: <ReferralSmsTemplateVariant>[
            ReferralSmsTemplateVariant(
              id: 'en',
              languageLabel: 'English',
              body: '',
            ),
            ReferralSmsTemplateVariant(
              id: 'ne',
              languageLabel: 'Nepali',
              body: '',
            ),
          ],
        ),
        ReferralSmsTemplateGroup(
          id: 'portal_invite',
          title: 'Doctor: portal invite',
          tokensHint:
              'You can use: {doctor_name} {patient_name} {clinic_name} {status} {link}',
          variants: <ReferralSmsTemplateVariant>[
            ReferralSmsTemplateVariant(
              id: 'en',
              languageLabel: 'English',
              body: '',
            ),
            ReferralSmsTemplateVariant(
              id: 'ne',
              languageLabel: 'Nepali',
              body: '',
            ),
          ],
        ),
        ReferralSmsTemplateGroup(
          id: 'status_changed',
          title: "Doctor: patient's status changed",
          tokensHint:
              'You can use: {doctor_name} {patient_name} {clinic_name} {status} {link}',
          variants: <ReferralSmsTemplateVariant>[
            ReferralSmsTemplateVariant(
              id: 'en',
              languageLabel: 'English',
              body: '',
            ),
            ReferralSmsTemplateVariant(
              id: 'ne',
              languageLabel: 'Nepali',
              body: '',
            ),
          ],
        ),
      ];

  final RefreshCallback onRefresh;
  final ReferralSharingSettings? settings;
  final List<AppDropdownOption<String>> smsLanguageOptions;
  final List<ReferralSmsTemplateGroup> smsTemplates;
  final bool isSavingSettings;
  final ValueChanged<ReferralSharingSettings>? onSaveSharingSettings;
  final ValueChanged<ReferralSmsTemplateSavePayload>? onSaveSmsTemplate;

  @override
  State<ReferralsSharingTab> createState() => _ReferralsSharingTabState();
}

class _ReferralsSharingTabState extends State<ReferralsSharingTab> {
  late ReferralSharingSettings _draft;
  late final TextEditingController _sessionsController;
  late final TextEditingController _droppedDaysController;

  @override
  void initState() {
    super.initState();
    _draft = widget.settings ?? const ReferralSharingSettings();
    _sessionsController = TextEditingController(
      text: _draft.progressReportEverySessions?.toString() ?? '',
    );
    _droppedDaysController = TextEditingController(
      text: _draft.markDroppedAfterDays?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant ReferralsSharingTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings && widget.settings != null) {
      _draft = widget.settings!;
      _sessionsController.text =
          _draft.progressReportEverySessions?.toString() ?? '';
      _droppedDaysController.text =
          _draft.markDroppedAfterDays?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _sessionsController.dispose();
    _droppedDaysController.dispose();
    super.dispose();
  }

  void _handleSaveSettings() {
    final sessions = int.tryParse(_sessionsController.text.trim());
    final droppedDays = int.tryParse(_droppedDaysController.text.trim());
    final payload = _draft.copyWith(
      progressReportEverySessions: sessions,
      markDroppedAfterDays: droppedDays,
    );
    widget.onSaveSharingSettings?.call(payload);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final enabled = !widget.isSavingSettings;

    final validLangId =
        _draft.smsLanguageId != null &&
            widget.smsLanguageOptions.any(
              (o) => o.value == _draft.smsLanguageId,
            )
        ? _draft.smsLanguageId
        : null;

    return RefreshIndicator(
      color: colors.brandPrimary,
      backgroundColor: colors.surface,
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s16,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        children: <Widget>[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  s.whatDoctorsSee,
                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Only for patients who agreed to share progress with their doctor. Without that consent the doctor sees just the status. Session notes and bills are never shown.',
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const AppGap.s12(),
                AppCheckboxTile(
                  title: 'Diagnosis',
                  value: _draft.shareDiagnosis,
                  enabled: enabled,
                  onChanged: (v) =>
                      setState(() => _draft = _draft.copyWith(shareDiagnosis: v)),
                ),
                AppCheckboxTile(
                  title:
                      'Treatment plan summary (frequency, goals, precautions)',
                  value: _draft.shareTreatmentPlan,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(shareTreatmentPlan: v),
                  ),
                ),
                AppCheckboxTile(
                  title: 'Progress charts (pain, outcome scores)',
                  value: _draft.shareProgressCharts,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(shareProgressCharts: v),
                  ),
                ),
                AppCheckboxTile(
                  title: 'Attendance (sessions attended, last and next visit)',
                  value: _draft.shareAttendance,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(shareAttendance: v),
                  ),
                ),
                AppCheckboxTile(
                  title: 'Discharge summary',
                  value: _draft.shareDischargeSummary,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(shareDischargeSummary: v),
                  ),
                ),
                AppCheckboxTile(
                  title:
                      "Email each doctor a summary of last month's referrals early in every Nepali month (free)",
                  value: _draft.emailMonthlySummary,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(emailMonthlySummary: v),
                  ),
                ),
                const AppGap.s12(),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final stack = constraints.maxWidth < 300 || textScale > 1.2;
                    final sessionsField = AppTextField(
                      controller: _sessionsController,
                      label: 'Send a progress report every ... sessions',
                      helperText: '0 = never',
                      enabled: enabled,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                    );
                    final droppedField = AppTextField(
                      controller: _droppedDaysController,
                      label: 'Mark dropped after ... days without a visit',
                      helperText: '0 = never',
                      enabled: enabled,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                    );

                    if (stack) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          sessionsField,
                          const AppGap.s12(),
                          droppedField,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: sessionsField),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(child: droppedField),
                      ],
                    );
                  },
                ),
                const AppGap.s20(),
                const AppDivider(),
                const AppGap.s16(),
                Text(
                  s.smsToDoctors,
                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'A short text when a referred patient is registered, starts treatment, is discharged or stops coming, for red flags and referrals back, and with the portal invite. It never contains clinical detail, only the patient\'s short name and a link to the portal. Each SMS uses your SMS credits; emails are free.',
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const AppGap.s12(),
                AppCheckboxTile(
                  title: s.sendSmsToDoctors,
                  value: _draft.sendSmsToDoctors,
                  enabled: enabled,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(sendSmsToDoctors: v),
                  ),
                ),
                const AppGap.s8(),
                AppDropdownField<String>(
                  label: s.smsLanguage,
                  hintText: s.selectLanguage,
                  enabled: enabled && widget.smsLanguageOptions.isNotEmpty,
                  value: validLangId,
                  options: widget.smsLanguageOptions,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(smsLanguageId: v),
                  ),
                ),
                const AppGap.s16(),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: widget.isSavingSettings ? s.saving : s.save,
                    onPressed: enabled && widget.onSaveSharingSettings != null
                        ? _handleSaveSettings
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s16(),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  s.smsWording,
                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const AppGap.s12(),
                if (widget.smsTemplates.isEmpty)
                  EmptyState(
                    icon: Icons.sms_outlined,
                    title: s.noSmsTemplatesLoaded,
                    message:
                        'Doctor notification templates will appear here once loaded.',
                  )
                else
                  ...List<Widget>.generate(widget.smsTemplates.length, (index) {
                    final group = widget.smsTemplates[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          group.title,
                          style: (textTheme.titleSmall ?? const TextStyle())
                              .copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (group.tokensHint.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            group.tokensHint,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(color: colors.textSubtle),
                          ),
                        ],
                        const AppGap.s12(),
                        ...group.variants.map(
                          (variant) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.s16,
                            ),
                            child: _SmsVariantEditor(
                              groupId: group.id,
                              variant: variant,
                              onSave: widget.onSaveSmsTemplate,
                            ),
                          ),
                        ),
                        if (index < widget.smsTemplates.length - 1) ...<Widget>[
                          const AppDivider(),
                          const AppGap.s16(),
                        ],
                      ],
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmsVariantEditor extends StatefulWidget {
  const _SmsVariantEditor({
    required this.groupId,
    required this.variant,
    this.onSave,
  });

  final String groupId;
  final ReferralSmsTemplateVariant variant;
  final ValueChanged<ReferralSmsTemplateSavePayload>? onSave;

  @override
  State<_SmsVariantEditor> createState() => _SmsVariantEditorState();
}

class _SmsVariantEditorState extends State<_SmsVariantEditor> {
  late final TextEditingController _controller;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.variant.body);
    _enabled = widget.variant.enabled;
  }

  @override
  void didUpdateWidget(covariant _SmsVariantEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final idChanged = oldWidget.variant.id != widget.variant.id;
    if ((idChanged || oldWidget.variant.body != widget.variant.body) &&
        _controller.text != widget.variant.body) {
      _controller.text = widget.variant.body;
    }
    if (idChanged || oldWidget.variant.enabled != widget.variant.enabled) {
      _enabled = widget.variant.enabled;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final charCount = _controller.text.length;
    final isNepali =
        widget.variant.id.toLowerCase() == 'ne' ||
        widget.variant.languageLabel.toLowerCase().contains('nepali');
    final perSms = isNepali ? 70 : 160;
    final smsCredits = charCount == 0 ? 0 : ((charCount - 1) ~/ perSms) + 1;
    final creditText = widget.variant.creditsHelperText.isNotEmpty
        ? widget.variant.creditsHelperText
        : isNepali
        ? '$smsCredits SMS ${smsCredits == 1 ? 'credit' : 'credits'} (Nepali text: 70 per SMS)'
        : '$smsCredits SMS ${smsCredits == 1 ? 'credit' : 'credits'}';
    final counterParts = <String>['$charCount characters', creditText];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AppMultilineField(
          controller: _controller,
          label: widget.variant.languageLabel,
          hintText: isNepali
              ? 'Write Nepali SMS message...'
              : 'Write English SMS message...',
          minLines: 3,
          maxLines: 5,
          showCounter: false,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 4),
        Text(
          counterParts.join(' · '),
          style: AppTextStyles.tabular(
            (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s12,
          runSpacing: AppSpacing.s8,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Checkbox(
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v ?? false),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    AppStrings.of(context).sendThisMessage,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            AppButton(
              label: AppStrings.of(context).save,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: widget.onSave != null
                  ? () => widget.onSave!(
                      ReferralSmsTemplateSavePayload(
                        groupId: widget.groupId,
                        variantId: widget.variant.id,
                        body: _controller.text,
                        enabled: _enabled,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
