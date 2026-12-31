import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/campaigns_view_models.dart';

/// Modal bottom-sheet form matching the New campaign screenshot.
///
/// Zero static/hardcoded templates or audience options — callers supply
/// [templateOptions] and [audienceOptions] once connected to the backend API.
class CampaignFormSheet extends StatefulWidget {
  const CampaignFormSheet({
    this.templateOptions = const <AppDropdownOption<String>>[],
    this.templates = const <CampaignTemplateItem>[],
    this.audienceOptions = const <AppDropdownOption<String>>[],
    this.initialTemplateId,
    this.initialName = '',
    this.initialSubject = '',
    this.initialMessage = '',
    this.initialAudienceId,
    this.submitLabel = 'Save and preview',
    this.onTemplateSelected,
    super.key,
  });

  final List<AppDropdownOption<String>> templateOptions;
  final List<CampaignTemplateItem> templates;
  final List<AppDropdownOption<String>> audienceOptions;
  final String? initialTemplateId;
  final String initialName;
  final String initialSubject;
  final String initialMessage;
  final String? initialAudienceId;
  final String submitLabel;
  final ValueChanged<String?>? onTemplateSelected;

  static Future<CampaignFormData?> show(
    BuildContext context, {
    String title = 'New campaign',
    List<AppDropdownOption<String>> templateOptions =
        const <AppDropdownOption<String>>[],
    List<CampaignTemplateItem> templates = const <CampaignTemplateItem>[],
    List<AppDropdownOption<String>> audienceOptions =
        const <AppDropdownOption<String>>[],
    String? initialTemplateId,
    String initialName = '',
    String initialSubject = '',
    String initialMessage = '',
    String? initialAudienceId,
    String submitLabel = 'Save and preview',
    ValueChanged<String?>? onTemplateSelected,
  }) {
    return AppBottomSheet.show<CampaignFormData>(
      context,
      title: title,
      showCloseButton: true,
      builder: (_) => CampaignFormSheet(
        templateOptions: templateOptions,
        templates: templates,
        audienceOptions: audienceOptions,
        initialTemplateId: initialTemplateId,
        initialName: initialName,
        initialSubject: initialSubject,
        initialMessage: initialMessage,
        initialAudienceId: initialAudienceId,
        submitLabel: submitLabel,
        onTemplateSelected: onTemplateSelected,
      ),
    );
  }

  @override
  State<CampaignFormSheet> createState() => _CampaignFormSheetState();
}

class _CampaignFormSheetState extends State<CampaignFormSheet> {
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String? _templateId;
  String? _audienceId;

  String? _nameError;
  String? _subjectError;
  String? _messageError;

  @override
  void initState() {
    super.initState();
    _templateId = widget.initialTemplateId;
    _nameController.text = widget.initialName;
    _subjectController.text = widget.initialSubject;
    _messageController.text = widget.initialMessage;
    _audienceId = widget.initialAudienceId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    final nameErr = name.isEmpty ? 'Enter campaign name.' : null;
    final subjectErr = subject.isEmpty ? 'Enter email subject.' : null;
    final messageErr = message.isEmpty ? 'Enter campaign message.' : null;

    if (nameErr != null || subjectErr != null || messageErr != null) {
      setState(() {
        _nameError = nameErr;
        _subjectError = subjectErr;
        _messageError = messageErr;
      });
      return;
    }

    Navigator.of(context).pop(
      CampaignFormData(
        templateId: _templateId,
        name: name,
        subject: subject,
        message: message,
        audienceId: _audienceId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);

    final effectiveTemplateOptions = widget.templateOptions.isNotEmpty
        ? widget.templateOptions
        : widget.templates
              .map(
                (t) => AppDropdownOption<String>(value: t.key, label: t.title),
              )
              .toList(growable: false);

    final validTemplate =
        _templateId != null &&
            effectiveTemplateOptions.any((o) => o.value == _templateId)
        ? _templateId
        : null;
    final validAudience =
        _audienceId != null &&
            widget.audienceOptions.any((o) => o.value == _audienceId)
        ? _audienceId
        : null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppDropdownField<String>(
                  label: s.startFrom,
                  hintText: '—',
                  enabled: effectiveTemplateOptions.isNotEmpty,
                  value: validTemplate,
                  options: effectiveTemplateOptions,
                  onChanged: (value) {
                    final preset = value == null
                        ? null
                        : widget.templates
                              .where((t) => t.key == value)
                              .firstOrNull;
                    setState(() {
                      _templateId = value;
                      if (preset != null) {
                        _nameController.text = preset.title;
                        _subjectController.text = preset.subject;
                        _messageController.text = preset.body;
                        _nameError = null;
                        _subjectError = null;
                        _messageError = null;
                      }
                    });
                    widget.onTemplateSelected?.call(value);
                  },
                ),
                const AppGap.s12(),
                AppTextField(
                  controller: _nameController,
                  label: s.campaignNameForYou,
                  isRequired: true,
                  errorText: _nameError,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const AppGap.s12(),
                AppTextField(
                  controller: _subjectController,
                  label: s.emailSubject,
                  isRequired: true,
                  errorText: _subjectError,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (_subjectError != null) {
                      setState(() => _subjectError = null);
                    }
                  },
                ),
              ],
            ),
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppMultilineField(
                  controller: _messageController,
                  label: s.messageLabel,
                  isRequired: true,
                  errorText: _messageError,
                  minLines: 4,
                  maxLines: 7,
                  showCounter: false,
                  onChanged: (_) {
                    if (_messageError != null) {
                      setState(() => _messageError = null);
                    }
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  "{name} becomes the patient's first name and {clinic} your clinic's name.",
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppDropdownField<String>(
                  label: s.sendTo,
                  hintText: s.selectAudience,
                  enabled: widget.audienceOptions.isNotEmpty,
                  value: validAudience,
                  options: widget.audienceOptions,
                  onChanged: (value) => setState(() => _audienceId = value),
                ),
                const SizedBox(height: 6),
                Text(
                  "Only patients with an email whose latest choice is 'May receive offers and news' get it, and each one only once.",
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s20(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 270 || textScale > 1.2;
              final saveBtn = AppButton(
                label: widget.submitLabel == 'Save and preview'
                    ? s.saveAndPreview
                    : widget.submitLabel,
                isFullWidth: true,
                onPressed: _submit,
              );
              final cancelBtn = AppButton(
                label: s.cancel,
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              );

              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    saveBtn,
                    const AppGap.s8(),
                    cancelBtn,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(flex: 3, child: saveBtn),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(flex: 2, child: cancelBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
