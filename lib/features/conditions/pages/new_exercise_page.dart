import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/condition_model.dart';
import '../data/conditions_api_service.dart';
import '../data/exercise_model.dart';

class NewExercisePage extends StatefulWidget {
  const NewExercisePage({
    this.initialExercise,
    this.regionOptions = const <String>[],
    this.conditionsApiService,
    super.key,
  });

  final ExerciseModel? initialExercise;
  final List<String> regionOptions;
  final ConditionsApiService? conditionsApiService;

  @override
  State<NewExercisePage> createState() => _NewExercisePageState();
}

class _NewExercisePageState extends State<NewExercisePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nepaliNameController = TextEditingController();
  final _bodyRegionController = TextEditingController();
  final _purposeController = TextEditingController();
  final _videoLinkController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _holdController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _nepaliInstructionsController = TextEditingController();

  late final ConditionsApiService _api;
  String? _selectedRegion;
  ExerciseDifficulty _difficulty = ExerciseDifficulty.easy;
  bool _isActive = true;
  bool _showOnWebsite = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing =>
      widget.initialExercise != null &&
      widget.initialExercise!.id.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _api = widget.conditionsApiService ?? ConditionsApiService();
    final initial = widget.initialExercise;
    if (initial != null) {
      _nameController.text = initial.name;
      _nepaliNameController.text = initial.nameNe;
      _bodyRegionController.text = initial.bodyRegion;
      _purposeController.text = initial.purpose;
      _videoLinkController.text = initial.videoUrl;
      _setsController.text = initial.defaultSets > 0
          ? '${initial.defaultSets}'
          : '';
      _repsController.text = initial.defaultReps > 0
          ? '${initial.defaultReps}'
          : '';
      _holdController.text = '${initial.defaultHoldSeconds}';
      _instructionsController.text = initial.instructions;
      _nepaliInstructionsController.text = initial.instructionsNe;
      _difficulty = initial.difficultyLevel;
      _isActive = initial.active;
      _showOnWebsite = initial.isPublic;
    }
    if (widget.regionOptions.isNotEmpty) {
      _selectedRegion =
          initial != null && widget.regionOptions.contains(initial.bodyRegion)
          ? initial.bodyRegion
          : widget.regionOptions.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nepaliNameController.dispose();
    _bodyRegionController.dispose();
    _purposeController.dispose();
    _videoLinkController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _holdController.dispose();
    _instructionsController.dispose();
    _nepaliInstructionsController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  String? _validateVideoLink(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Enter a valid URL starting with https://';
    }
    return null;
  }

  String? _validatePositiveInt(String? value, {bool allowZero = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return allowZero ? null : 'Enter a number';
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return 'Enter a number';
    if (allowZero ? parsed < 0 : parsed <= 0) {
      return allowZero ? '0 or more' : 'Must be 1+';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final bodyRegion = widget.regionOptions.isNotEmpty
        ? (_selectedRegion ?? '')
        : _bodyRegionController.text.trim();
    final holdText = _holdController.text.trim();

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final saved = _isEditing
          ? await _api.updateExercise(
              id: widget.initialExercise!.id,
              name: _nameController.text.trim(),
              nameNe: _nepaliNameController.text.trim(),
              bodyRegion: bodyRegion,
              purpose: _purposeController.text.trim(),
              difficulty: _difficulty.name,
              instructions: _instructionsController.text.trim(),
              instructionsNe: _nepaliInstructionsController.text.trim(),
              videoUrl: _videoLinkController.text.trim(),
              defaultSets: int.parse(_setsController.text.trim()),
              defaultReps: int.parse(_repsController.text.trim()),
              defaultHoldSeconds: holdText.isEmpty ? 0 : int.parse(holdText),
              active: _isActive,
              isPublic: _showOnWebsite,
            )
          : await _api.createExercise(
              name: _nameController.text.trim(),
              nameNe: _nepaliNameController.text.trim(),
              bodyRegion: bodyRegion,
              purpose: _purposeController.text.trim(),
              difficulty: _difficulty.name,
              instructions: _instructionsController.text.trim(),
              instructionsNe: _nepaliInstructionsController.text.trim(),
              videoUrl: _videoLinkController.text.trim(),
              defaultSets: int.parse(_setsController.text.trim()),
              defaultReps: int.parse(_repsController.text.trim()),
              defaultHoldSeconds: holdText.isEmpty ? 0 : int.parse(holdText),
              active: _isActive,
              isPublic: _showOnWebsite,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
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
        _errorMessage = _isEditing
            ? 'Unable to save exercise. Please try again.'
            : 'Unable to add exercise. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_isSubmitting,
      child: AppScaffold(
        appBar: AppAppBar(title: _isEditing ? 'Edit exercise' : 'New exercise'),
        bottomNavigationBar: AppBottomActionBar(
          primaryLabel: _isEditing ? 'Save exercise' : 'Add exercise',
          secondaryLabel: 'Close',
          isPrimaryLoading: _isSubmitting,
          isPrimaryEnabled: !_isSubmitting,
          isSecondaryEnabled: !_isSubmitting,
          onPrimary: _handleSubmit,
          onSecondary: () => Navigator.of(context).maybePop(),
        ),
        body: Form(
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
                if (_errorMessage != null &&
                    _errorMessage!.isNotEmpty) ...<Widget>[
                  AppBanner(title: _errorMessage!, tone: StatusTone.danger),
                  const AppGap.s16(),
                ],
                AppCard(
                  header: const _SectionTitle(
                    icon: Icons.fitness_center_rounded,
                    title: 'Exercise details',
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppTextField(
                        controller: _nameController,
                        label: 'Name',
                        isRequired: true,
                        hintText: 'Enter exercise name',
                        enabled: !_isSubmitting,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _validateRequired(v, 'Exercise name is required.'),
                      ),
                      const AppGap.s12(),
                      AppTextField(
                        controller: _nepaliNameController,
                        label: 'Name (Nepali)',
                        hintText: 'Optional Nepali name',
                        enabled: !_isSubmitting,
                        textInputAction: TextInputAction.next,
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
                          textInputAction: TextInputAction.next,
                        ),
                      const AppGap.s12(),
                      AppTextField(
                        controller: _purposeController,
                        label: 'Purpose',
                        hintText: 'mobility, strength, stretch...',
                        enabled: !_isSubmitting,
                        textInputAction: TextInputAction.next,
                      ),
                      const AppGap.s12(),
                      AppDropdownField<ExerciseDifficulty>(
                        label: 'Difficulty',
                        value: _difficulty,
                        enabled: !_isSubmitting,
                        options: ExerciseDifficulty.values
                            .map(
                              (level) => AppDropdownOption<ExerciseDifficulty>(
                                value: level,
                                label: level.label,
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _difficulty = value);
                          }
                        },
                      ),
                      const AppGap.s12(),
                      AppTextField(
                        controller: _videoLinkController,
                        label: 'Video link',
                        hintText: 'https://youtube.com/...',
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.next,
                        validator: _validateVideoLink,
                      ),
                    ],
                  ),
                ),
                const AppGap.s16(),
                AppCard(
                  header: const _SectionTitle(
                    icon: Icons.repeat_rounded,
                    title: 'Prescription',
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final digitsOnly = <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ];

                      final setsField = AppTextField(
                        controller: _setsController,
                        label: 'Sets',
                        isRequired: true,
                        hintText: '0',
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly,
                        textInputAction: TextInputAction.next,
                        validator: _validatePositiveInt,
                      );
                      final repsField = AppTextField(
                        controller: _repsController,
                        label: 'Reps',
                        isRequired: true,
                        hintText: '0',
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly,
                        textInputAction: TextInputAction.next,
                        validator: _validatePositiveInt,
                      );
                      final holdField = AppTextField(
                        controller: _holdController,
                        label: 'Hold (s)',
                        hintText: '0',
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: digitsOnly,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            _validatePositiveInt(v, allowZero: true),
                      );

                      if (constraints.maxWidth < 290 || textScale > 1.2) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(child: setsField),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(child: repsField),
                              ],
                            ),
                            const AppGap.s12(),
                            holdField,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(child: setsField),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(child: repsField),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(child: holdField),
                        ],
                      );
                    },
                  ),
                ),
                const AppGap.s16(),
                AppCard(
                  header: const _SectionTitle(
                    icon: Icons.notes_rounded,
                    title: 'Instructions',
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      AppMultilineField(
                        controller: _instructionsController,
                        label: 'Instructions',
                        hintText: 'Write step-by-step exercise instructions...',
                        enabled: !_isSubmitting,
                        minLines: 3,
                        maxLines: 5,
                      ),
                      const AppGap.s12(),
                      AppMultilineField(
                        controller: _nepaliInstructionsController,
                        label: 'Instructions (Nepali)',
                        hintText: 'Optional Nepali instructions...',
                        enabled: !_isSubmitting,
                        minLines: 3,
                        maxLines: 5,
                      ),
                    ],
                  ),
                ),
                const AppGap.s16(),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  child: Column(
                    children: <Widget>[
                      AppCheckboxTile(
                        title: 'Active (can be added to templates)',
                        value: _isActive,
                        enabled: !_isSubmitting,
                        onChanged: (value) => setState(() => _isActive = value),
                      ),
                      Divider(height: 1, thickness: 1, color: colors.border),
                      AppCheckboxTile(
                        title: "Show in the website's exercise library",
                        value: _showOnWebsite,
                        enabled: !_isSubmitting,
                        onChanged: (value) =>
                            setState(() => _showOnWebsite = value),
                      ),
                    ],
                  ),
                ),
                const AppGap.s8(),
                Text(
                  'Fields marked with * are required.',
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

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
