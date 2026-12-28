import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/condition_detail_model.dart';
import '../data/condition_model.dart';
import '../data/conditions_api_service.dart';
import '../data/exercise_model.dart';
import '../widgets/treatment_template_card.dart';

enum ConditionFormAction { saved, deleted }

class ConditionFormResult {
  const ConditionFormResult._({required this.action, this.condition});

  const ConditionFormResult.saved(ConditionModel condition)
    : this._(action: ConditionFormAction.saved, condition: condition);

  const ConditionFormResult.deleted()
    : this._(action: ConditionFormAction.deleted);

  final ConditionFormAction action;
  final ConditionModel? condition;
}

class ConditionFormPage extends StatefulWidget {
  const ConditionFormPage({
    this.initialCondition,
    this.conditionsApiService,
    this.regionOptions = const <String>[],
    this.categoryOptions = const <String>[],
    this.availableExercises = const <ExerciseModel>[],
    super.key,
  });

  final ConditionModel? initialCondition;
  final ConditionsApiService? conditionsApiService;
  final List<String> regionOptions;
  final List<String> categoryOptions;
  final List<ExerciseModel> availableExercises;

  @override
  State<ConditionFormPage> createState() => _ConditionFormPageState();
}

class _ConditionFormPageState extends State<ConditionFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final ConditionsApiService _api;
  late final TextEditingController _nameController;
  late final TextEditingController _nepaliNameController;
  late final TextEditingController _bodyRegionController;
  late final TextEditingController _categoryController;
  late final TextEditingController _icdCodeController;
  late final TextEditingController _summaryController;
  late final TextEditingController _redFlagsController;
  late final TextEditingController _outcomeMeasuresController;
  late final TextEditingController _specialTestsController;
  late final TextEditingController _slugController;
  late final TextEditingController _whatItIsController;
  late final TextEditingController _symptomsController;
  late final TextEditingController _causesController;
  late final TextEditingController _howPhysioHelpsController;
  late final TextEditingController _whatToExpectController;
  late final TextEditingController _homeTipsController;

  String? _selectedRegion;
  String? _selectedCategory;
  bool _isActive = true;
  bool _isPublic = false;
  bool _isLoadingDetail = false;
  bool _isSubmitting = false;
  bool _isDeleting = false;
  String? _detailError;
  String? _actionError;
  final List<TreatmentTemplateDraft> _templates = <TreatmentTemplateDraft>[];

  bool get _isEditing => widget.initialCondition != null;

  bool get _shouldFetchDetail =>
      widget.initialCondition != null &&
      widget.initialCondition!.id.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _api = widget.conditionsApiService ?? ConditionsApiService();
    final initial = widget.initialCondition;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _nepaliNameController = TextEditingController(text: initial?.nameNe ?? '');
    _bodyRegionController = TextEditingController(
      text: initial?.bodyRegion ?? '',
    );
    _categoryController = TextEditingController(text: initial?.category ?? '');
    _icdCodeController = TextEditingController(text: initial?.icd10 ?? '');
    _summaryController = TextEditingController(text: initial?.summary ?? '');
    _redFlagsController = TextEditingController();
    _outcomeMeasuresController = TextEditingController();
    _specialTestsController = TextEditingController();
    _slugController = TextEditingController(text: initial?.slug ?? '');
    _whatItIsController = TextEditingController();
    _symptomsController = TextEditingController();
    _causesController = TextEditingController();
    _howPhysioHelpsController = TextEditingController();
    _whatToExpectController = TextEditingController();
    _homeTipsController = TextEditingController();

    _isActive = initial?.active ?? true;
    _isPublic = initial?.isPublic ?? false;

    if (widget.regionOptions.isNotEmpty) {
      _selectedRegion =
          initial != null && widget.regionOptions.contains(initial.bodyRegion)
          ? initial.bodyRegion
          : widget.regionOptions.first;
    }
    if (widget.categoryOptions.isNotEmpty) {
      _selectedCategory =
          initial != null && widget.categoryOptions.contains(initial.category)
          ? initial.category
          : widget.categoryOptions.first;
    }

    _slugController.addListener(_onSlugChanged);

    if (_shouldFetchDetail) {
      _loadDetail();
    }
  }

  void _onSlugChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadDetail() async {
    final id = widget.initialCondition!.id;
    setState(() {
      _isLoadingDetail = true;
      _detailError = null;
    });

    try {
      final detail = await _api.fetchConditionDetail(id);
      if (!mounted) return;
      _applyDetail(detail);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _detailError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetail = false;
        _detailError = 'Unable to load condition details. Please try again.';
      });
    }
  }

  void _applyDetail(ConditionDetailModel detail) {
    _nameController.text = detail.name;
    _nepaliNameController.text = detail.nameNe;
    _bodyRegionController.text = detail.bodyRegion;
    _categoryController.text = detail.category;
    _icdCodeController.text = detail.icd10;
    _summaryController.text = detail.summary;
    _redFlagsController.text = detail.redFlags.join('\n');
    _outcomeMeasuresController.text = detail.outcomeMeasures.join('\n');
    _specialTestsController.text = detail.specialTests.join('\n');
    _slugController.text = detail.slug;
    _whatItIsController.text = detail.description;
    _symptomsController.text = detail.symptoms;
    _causesController.text = detail.causes;
    _howPhysioHelpsController.text = detail.howPhysioHelps;
    _whatToExpectController.text = detail.expect;
    _homeTipsController.text = detail.selfCare;

    for (final existing in _templates) {
      existing.dispose();
    }
    _templates.clear();

    for (final template in detail.templates) {
      final draft = TreatmentTemplateDraft(
        name: template.name,
        frequency: template.frequency,
        sessionsFrom: template.sessionsMin?.toString() ?? '',
        sessionsTo: template.sessionsMax?.toString() ?? '',
        manualTherapy: template.manualTherapy.join('\n'),
        precautions: template.precautions,
        homeAdvice: template.homeAdvice,
        isDefault: template.isDefault,
      );
      for (final modality in template.modalities) {
        draft.modalities.add(
          ModalityDraft(name: modality.name, duration: modality.params),
        );
      }
      for (final ex in template.exerciseDetails) {
        draft.exercises.add(
          TemplateExerciseDraft(
            exerciseId: ex.exercise,
            name: ex.name,
            sets: ex.sets > 0 ? '${ex.sets}' : '',
            reps: ex.reps > 0 ? '${ex.reps}' : '',
            holdSeconds: '${ex.holdSeconds}',
          ),
        );
      }
      for (final phase in template.phases) {
        draft.phases.add(
          PhaseDraft(name: phase.name, description: phase.focus),
        );
      }
      _templates.add(draft);
    }

    setState(() {
      _isActive = detail.active;
      _isPublic = detail.isPublic;
      if (widget.regionOptions.isNotEmpty &&
          widget.regionOptions.contains(detail.bodyRegion)) {
        _selectedRegion = detail.bodyRegion;
      }
      if (widget.categoryOptions.isNotEmpty &&
          widget.categoryOptions.contains(detail.category)) {
        _selectedCategory = detail.category;
      }
      _isLoadingDetail = false;
      _detailError = null;
    });
  }

  @override
  void dispose() {
    _slugController.removeListener(_onSlugChanged);
    _nameController.dispose();
    _nepaliNameController.dispose();
    _bodyRegionController.dispose();
    _categoryController.dispose();
    _icdCodeController.dispose();
    _summaryController.dispose();
    _redFlagsController.dispose();
    _outcomeMeasuresController.dispose();
    _specialTestsController.dispose();
    _slugController.dispose();
    _whatItIsController.dispose();
    _symptomsController.dispose();
    _causesController.dispose();
    _howPhysioHelpsController.dispose();
    _whatToExpectController.dispose();
    _homeTipsController.dispose();
    for (final template in _templates) {
      template.dispose();
    }
    super.dispose();
  }

  List<String> _splitLines(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  Future<void> _handleSave() async {
    if (_isSubmitting || _isDeleting) return;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final name = _nameController.text.trim();
    final slugInput = _slugController.text.trim();
    final slug = slugInput.isNotEmpty
        ? slugInput
        : name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final bodyRegion = widget.regionOptions.isNotEmpty
        ? (_selectedRegion ?? '')
        : _bodyRegionController.text.trim();
    final category = widget.categoryOptions.isNotEmpty
        ? (_selectedCategory ?? '')
        : _categoryController.text.trim();

    if (!_shouldFetchDetail) {
      Navigator.of(context).pop(
        ConditionFormResult.saved(
          ConditionModel(
            id: widget.initialCondition?.id ?? '',
            name: name,
            nameNe: _nepaliNameController.text.trim(),
            slug: slug,
            bodyRegion: bodyRegion,
            category: category,
            icd10: _icdCodeController.text.trim().toUpperCase(),
            summary: _summaryController.text.trim(),
            isPublic: _isPublic,
            active: _isActive,
            templateCount: _templates.length,
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });

    try {
      final updated = await _api.updateCondition(
        id: widget.initialCondition!.id,
        name: name,
        nameNe: _nepaliNameController.text.trim(),
        slug: slug,
        bodyRegion: bodyRegion,
        category: category,
        icd10: _icdCodeController.text.trim().toUpperCase(),
        active: _isActive,
        summary: _summaryController.text.trim(),
        redFlags: _splitLines(_redFlagsController.text),
        outcomeMeasures: _splitLines(_outcomeMeasuresController.text),
        specialTests: _splitLines(_specialTestsController.text),
        isPublic: _isPublic,
        description: _whatItIsController.text.trim(),
        symptoms: _symptomsController.text.trim(),
        causes: _causesController.text.trim(),
        howPhysioHelps: _howPhysioHelpsController.text.trim(),
        expect: _whatToExpectController.text.trim(),
        selfCare: _homeTipsController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        ConditionFormResult.saved(
          ConditionModel(
            id: updated.id,
            name: updated.name,
            nameNe: updated.nameNe,
            slug: updated.slug,
            bodyRegion: updated.bodyRegion,
            category: updated.category,
            icd10: updated.icd10,
            summary: updated.summary,
            isPublic: updated.isPublic,
            active: updated.active,
            templateCount: updated.templates.length,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _actionError = error.message;
      });
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      const fallback = 'Unable to save condition. Please try again.';
      setState(() {
        _isSubmitting = false;
        _actionError = fallback;
      });
      AppSnackbar.error(context, message: fallback);
    }
  }

  Future<void> _handleDelete() async {
    if (_isSubmitting || _isDeleting) return;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Delete condition',
      message:
          'Are you sure you want to remove "${_nameController.text.trim()}"?',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    if (!_shouldFetchDetail) {
      Navigator.of(context).pop(const ConditionFormResult.deleted());
      return;
    }

    setState(() {
      _isDeleting = true;
      _actionError = null;
    });

    try {
      await _api.deleteCondition(widget.initialCondition!.id);
      if (!mounted) return;
      Navigator.of(context).pop(const ConditionFormResult.deleted());
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _actionError = error.message;
      });
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      const fallback = 'Unable to delete condition. Please try again.';
      setState(() {
        _isDeleting = false;
        _actionError = fallback;
      });
      AppSnackbar.error(context, message: fallback);
    }
  }

  void _addTemplate() {
    setState(() {
      _templates.add(TreatmentTemplateDraft(isDefault: _templates.isEmpty));
    });
  }

  void _removeTemplate(int index) {
    setState(() {
      final removed = _templates.removeAt(index);
      removed.dispose();
    });
  }

  Widget _buildLoadingBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s24,
      ),
      children: const <Widget>[
        SkeletonBox(width: double.infinity, height: 220),
        AppGap.s16(),
        SkeletonBox(width: double.infinity, height: 180),
        AppGap.s16(),
        SkeletonBox(width: double.infinity, height: 220),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final title = _isEditing
        ? (_nameController.text.trim().isNotEmpty
              ? _nameController.text.trim()
              : 'Condition')
        : 'New condition';
    final slugPreview = _slugController.text.trim();

    final showBottomBar = !_isLoadingDetail && _detailError == null;
    final isBusy = _isSubmitting || _isDeleting;

    return PopScope(
      canPop: !isBusy,
      child: AppScaffold(
        appBar: AppAppBar(title: title),
        bottomNavigationBar: showBottomBar
            ? AppBottomActionBar(
                primaryLabel: 'Save condition',
                secondaryLabel: 'Close',
                isPrimaryLoading: _isSubmitting,
                isPrimaryEnabled: !isBusy,
                isSecondaryEnabled: !isBusy,
                onPrimary: _handleSave,
                onSecondary: () => Navigator.of(context).maybePop(),
              )
            : null,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _isLoadingDetail
              ? KeyedSubtree(
                  key: const ValueKey<String>('loading'),
                  child: _buildLoadingBody(),
                )
              : _detailError != null
              ? KeyedSubtree(
                  key: const ValueKey<String>('error'),
                  child: ErrorView(
                    title: 'Could not load condition',
                    message: _detailError!,
                    retryLabel: 'Retry',
                    onRetry: _loadDetail,
                  ),
                )
              : Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMargin,
                      AppSpacing.s16,
                      AppSpacing.pageMargin,
                      AppSpacing.s24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (_actionError != null &&
                            _actionError!.isNotEmpty) ...<Widget>[
                          AppBanner(
                            title: _actionError!,
                            tone: StatusTone.danger,
                          ),
                          const AppGap.s16(),
                        ],
                        AppCard(
                          header: const _FormSectionHeader(
                            icon: Icons.medical_information_outlined,
                            title: 'Condition details',
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              AppTextField(
                                controller: _nameController,
                                label: 'Name',
                                isRequired: true,
                                hintText: 'Enter condition name',
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Condition name is required.';
                                  }
                                  return null;
                                },
                              ),
                              const AppGap.s12(),
                              AppTextField(
                                controller: _nepaliNameController,
                                label: 'Name (Nepali)',
                                hintText: 'Optional Nepali name',
                                textInputAction: TextInputAction.next,
                              ),
                              const AppGap.s12(),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final textScale = MediaQuery.textScalerOf(
                                    context,
                                  ).scale(1);
                                  final regionField =
                                      widget.regionOptions.isNotEmpty
                                      ? AppDropdownField<String>(
                                          label: 'Body region',
                                          value: _selectedRegion,
                                          options: widget.regionOptions
                                              .map(
                                                (
                                                  slug,
                                                ) => AppDropdownOption<String>(
                                                  value: slug,
                                                  label:
                                                      ConditionModel.formatBodyRegion(
                                                        slug,
                                                      ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) {
                                            if (value != null) {
                                              setState(
                                                () => _selectedRegion = value,
                                              );
                                            }
                                          },
                                        )
                                      : AppTextField(
                                          controller: _bodyRegionController,
                                          label: 'Body region',
                                          hintText: 'Enter body region',
                                          textInputAction: TextInputAction.next,
                                        );
                                  final categoryField =
                                      widget.categoryOptions.isNotEmpty
                                      ? AppDropdownField<String>(
                                          label: 'Category',
                                          value: _selectedCategory,
                                          options: widget.categoryOptions
                                              .map(
                                                (
                                                  slug,
                                                ) => AppDropdownOption<String>(
                                                  value: slug,
                                                  label:
                                                      ConditionModel.formatCategory(
                                                        slug,
                                                      ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (value) {
                                            if (value != null) {
                                              setState(
                                                () => _selectedCategory = value,
                                              );
                                            }
                                          },
                                        )
                                      : AppTextField(
                                          controller: _categoryController,
                                          label: 'Category',
                                          hintText: 'Enter category',
                                          textInputAction: TextInputAction.next,
                                        );

                                  if (constraints.maxWidth < 340 ||
                                      textScale > 1.15) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        regionField,
                                        const AppGap.s12(),
                                        categoryField,
                                      ],
                                    );
                                  }

                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Expanded(child: regionField),
                                      const SizedBox(width: AppSpacing.s12),
                                      Expanded(child: categoryField),
                                    ],
                                  );
                                },
                              ),
                              const AppGap.s12(),
                              AppTextField(
                                controller: _icdCodeController,
                                label: 'ICD-10',
                                hintText: 'Optional ICD-10 code',
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.next,
                              ),
                              const AppGap.s8(),
                              AppCheckboxTile(
                                title: 'Can be picked as a diagnosis (active)',
                                value: _isActive,
                                onChanged: (value) =>
                                    setState(() => _isActive = value),
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _summaryController,
                                label: 'Summary',
                                hintText: 'Brief clinical overview',
                                helperText: 'One or two sentences.',
                                minLines: 2,
                                maxLines: 4,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _redFlagsController,
                                label: 'Red flags',
                                hintText: 'Warning signs to screen for',
                                helperText: 'One per line.',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _outcomeMeasuresController,
                                label: 'Outcome measures',
                                hintText: 'Scores or scales used',
                                helperText: 'One per line.',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _specialTestsController,
                                label: 'Special tests',
                                hintText: 'Clinical examination tests',
                                helperText: 'One per line.',
                                minLines: 3,
                                maxLines: 5,
                              ),
                            ],
                          ),
                        ),
                        const AppGap.s16(),
                        AppCard(
                          header: const _FormSectionHeader(
                            icon: Icons.public_rounded,
                            title: 'Website page',
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              AppCheckboxTile(
                                title:
                                    'Show a page for this condition on the clinic website',
                                value: _isPublic,
                                onChanged: (value) =>
                                    setState(() => _isPublic = value),
                              ),
                              const AppGap.s12(),
                              AppTextField(
                                controller: _slugController,
                                label: 'Page address',
                                hintText: 'e.g. rotator-cuff',
                                helperText: slugPreview.isNotEmpty
                                    ? 'Clinic website: /conditions/$slugPreview'
                                    : 'Clinic website: /conditions/',
                                textInputAction: TextInputAction.next,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _whatItIsController,
                                label: 'What it is',
                                hintText:
                                    'Plain-language explanation for patients...',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _symptomsController,
                                label: 'Symptoms',
                                hintText: 'Common symptoms patients notice...',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _causesController,
                                label: 'Causes',
                                hintText:
                                    'Typical causes or contributing factors...',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _howPhysioHelpsController,
                                label: 'How physiotherapy helps',
                                hintText: 'How treatment supports recovery...',
                                minLines: 3,
                                maxLines: 5,
                              ),
                              const AppGap.s12(),
                              AppTextField(
                                controller: _whatToExpectController,
                                label: 'What to expect',
                                hintText: 'Typical recovery timeline',
                                helperText:
                                    'A typical range, never a promise, e.g. 6 to 10 sessions over a month.',
                                textInputAction: TextInputAction.next,
                              ),
                              const AppGap.s12(),
                              AppMultilineField(
                                controller: _homeTipsController,
                                label: 'What patients can do at home',
                                hintText: 'Safe self-care tips',
                                helperText:
                                    'Safe tips, one per line. Shown on the condition page.',
                                minLines: 3,
                                maxLines: 5,
                              ),
                            ],
                          ),
                        ),
                        if (_isEditing) ...<Widget>[
                          const AppGap.s12(),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppButton(
                              label: 'Delete condition',
                              leadingIcon: Icons.delete_outline_rounded,
                              variant: AppButtonVariant.dangerOutline,
                              size: AppButtonSize.compact,
                              isLoading: _isDeleting,
                              onPressed: isBusy ? null : _handleDelete,
                            ),
                          ),
                        ],
                        const AppGap.s24(),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: <Widget>[
                            Text(
                              'Treatment templates',
                              style:
                                  (textTheme.titleMedium ?? const TextStyle())
                                      .copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                            ),
                            AppButton(
                              label: 'Template',
                              leadingIcon: Icons.add_rounded,
                              variant: AppButtonVariant.secondary,
                              size: AppButtonSize.compact,
                              onPressed: _addTemplate,
                            ),
                          ],
                        ),
                        const AppGap.s12(),
                        if (_templates.isEmpty)
                          AppCard(
                            dense: true,
                            child: Text(
                              'No treatment templates added yet. Tap + Template to add one.',
                              style: (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(color: colors.textSubtle),
                            ),
                          )
                        else
                          ...List<Widget>.generate(_templates.length, (index) {
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index < _templates.length - 1
                                    ? AppSpacing.s12
                                    : 0,
                              ),
                              child: TreatmentTemplateCard(
                                index: index,
                                draft: _templates[index],
                                availableExercises: widget.availableExercises,
                                onChanged: () => setState(() {}),
                                onRemoveTemplate: () => _removeTemplate(index),
                              ),
                            );
                          }),
                        const AppGap.s12(),
                        Text(
                          'Fields marked with * are required.',
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(color: colors.textSubtle),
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

class _FormSectionHeader extends StatelessWidget {
  const _FormSectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: colors.textSecondary),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }
}
