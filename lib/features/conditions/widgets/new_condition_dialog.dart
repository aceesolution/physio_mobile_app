import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/condition_model.dart';
import '../data/conditions_api_service.dart';

class NewConditionDialog extends StatefulWidget {
  const NewConditionDialog({
    this.regionOptions = const <String>[],
    this.conditionsApiService,
    super.key,
  });

  final List<String> regionOptions;
  final ConditionsApiService? conditionsApiService;

  static Future<ConditionModel?> show(
    BuildContext context, {
    List<String> regionOptions = const <String>[],
    ConditionsApiService? conditionsApiService,
  }) {
    return showDialog<ConditionModel>(
      context: context,
      barrierDismissible: true,
      builder: (_) => NewConditionDialog(
        regionOptions: regionOptions,
        conditionsApiService: conditionsApiService,
      ),
    );
  }

  @override
  State<NewConditionDialog> createState() => _NewConditionDialogState();
}

class _NewConditionDialogState extends State<NewConditionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bodyRegionController = TextEditingController();
  late final ConditionsApiService _api;
  String? _selectedRegion;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _api = widget.conditionsApiService ?? ConditionsApiService();
    if (widget.regionOptions.isNotEmpty) {
      _selectedRegion = widget.regionOptions.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bodyRegionController.dispose();
    super.dispose();
  }

  Future<void> _handleAdd() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final bodyRegion = widget.regionOptions.isNotEmpty
        ? (_selectedRegion ?? '')
        : _bodyRegionController.text.trim();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final created = await _api.createCondition(
        name: name,
        bodyRegion: bodyRegion,
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        ConditionModel(
          id: created.id,
          name: created.name,
          nameNe: created.nameNe,
          slug: created.slug,
          bodyRegion: created.bodyRegion,
          category: created.category,
          icd10: created.icd10,
          summary: created.summary,
          isPublic: created.isPublic,
          active: created.active,
          templateCount: created.templates.length,
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = 'Unable to add condition. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_isSubmitting,
      child: Dialog(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.surface.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        ),
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageMargin,
          vertical: AppSpacing.s24,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'New condition',
                    style: (textTheme.titleMedium ?? const TextStyle())
                        .copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (_errorMessage != null &&
                      _errorMessage!.isNotEmpty) ...<Widget>[
                    const AppGap.s12(),
                    AppBanner(title: _errorMessage!, tone: StatusTone.danger),
                  ],
                  const AppGap.s16(),
                  AppTextField(
                    controller: _nameController,
                    label: 'Condition name',
                    isRequired: true,
                    hintText: 'Enter condition name',
                    enabled: !_isSubmitting,
                    textInputAction: TextInputAction.next,
                    autofocus: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Condition name is required.';
                      }
                      return null;
                    },
                  ),
                  const AppGap.s12(),
                  if (widget.regionOptions.isNotEmpty)
                    AppDropdownField<String>(
                      label: 'Body region',
                      value: _selectedRegion,
                      enabled: !_isSubmitting,
                      options: widget.regionOptions
                          .map(
                            (slug) => AppDropdownOption<String>(
                              value: slug,
                              label: ConditionModel.formatBodyRegion(slug),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedRegion = value);
                        }
                      },
                    )
                  else
                    AppTextField(
                      controller: _bodyRegionController,
                      label: 'Body region',
                      hintText: 'Enter body region',
                      enabled: !_isSubmitting,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleAdd(),
                    ),
                  const AppGap.s20(),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cancelButton = AppButton(
                        label: 'Cancel',
                        variant: AppButtonVariant.secondary,
                        isFullWidth: true,
                        onPressed: _isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                      );
                      final addButton = AppButton(
                        label: 'Add',
                        isFullWidth: true,
                        isLoading: _isSubmitting,
                        onPressed: _isSubmitting ? null : _handleAdd,
                      );

                      if (constraints.maxWidth < 250) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            addButton,
                            const AppGap.s8(),
                            cancelButton,
                          ],
                        );
                      }

                      return Row(
                        children: <Widget>[
                          Expanded(child: cancelButton),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(child: addButton),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
