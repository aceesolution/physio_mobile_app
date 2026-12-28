import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/exercise_model.dart';

class ModalityDraft {
  ModalityDraft({String name = '', String duration = ''})
    : nameController = TextEditingController(text: name),
      durationController = TextEditingController(text: duration);

  final TextEditingController nameController;
  final TextEditingController durationController;

  void dispose() {
    nameController.dispose();
    durationController.dispose();
  }
}

class TemplateExerciseDraft {
  TemplateExerciseDraft({
    required this.exerciseId,
    required this.name,
    String sets = '',
    String reps = '',
    String holdSeconds = '',
  }) : setsController = TextEditingController(text: sets),
       repsController = TextEditingController(text: reps),
       holdController = TextEditingController(text: holdSeconds);

  final String exerciseId;
  final String name;
  final TextEditingController setsController;
  final TextEditingController repsController;
  final TextEditingController holdController;

  void dispose() {
    setsController.dispose();
    repsController.dispose();
    holdController.dispose();
  }
}

class PhaseDraft {
  PhaseDraft({String name = '', String description = ''})
    : nameController = TextEditingController(text: name),
      descriptionController = TextEditingController(text: description);

  final TextEditingController nameController;
  final TextEditingController descriptionController;

  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
  }
}

class TreatmentTemplateDraft {
  TreatmentTemplateDraft({
    String name = '',
    String frequency = '',
    String sessionsFrom = '',
    String sessionsTo = '',
    String manualTherapy = '',
    String precautions = '',
    String homeAdvice = '',
    this.isDefault = false,
  }) : nameController = TextEditingController(text: name),
       frequencyController = TextEditingController(text: frequency),
       sessionsFromController = TextEditingController(text: sessionsFrom),
       sessionsToController = TextEditingController(text: sessionsTo),
       manualTherapyController = TextEditingController(text: manualTherapy),
       precautionsController = TextEditingController(text: precautions),
       homeAdviceController = TextEditingController(text: homeAdvice);

  final TextEditingController nameController;
  final TextEditingController frequencyController;
  final TextEditingController sessionsFromController;
  final TextEditingController sessionsToController;
  final TextEditingController manualTherapyController;
  final TextEditingController precautionsController;
  final TextEditingController homeAdviceController;
  final List<ModalityDraft> modalities = <ModalityDraft>[];
  final List<TemplateExerciseDraft> exercises = <TemplateExerciseDraft>[];
  final List<PhaseDraft> phases = <PhaseDraft>[];
  bool isDefault;

  void dispose() {
    nameController.dispose();
    frequencyController.dispose();
    sessionsFromController.dispose();
    sessionsToController.dispose();
    manualTherapyController.dispose();
    precautionsController.dispose();
    homeAdviceController.dispose();
    for (final item in modalities) {
      item.dispose();
    }
    for (final item in exercises) {
      item.dispose();
    }
    for (final item in phases) {
      item.dispose();
    }
  }
}

class TreatmentTemplateCard extends StatelessWidget {
  const TreatmentTemplateCard({
    required this.index,
    required this.draft,
    required this.availableExercises,
    required this.onChanged,
    required this.onRemoveTemplate,
    super.key,
  });

  final int index;
  final TreatmentTemplateDraft draft;
  final List<ExerciseModel> availableExercises;
  final VoidCallback onChanged;
  final VoidCallback onRemoveTemplate;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final digitsOnly = <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];

    final existingIds = draft.exercises.map((e) => e.exerciseId).toSet();
    final pickerOptions = availableExercises
        .where((e) => e.id.isNotEmpty && !existingIds.contains(e.id))
        .toList();

    return AppCard(
      header: Row(
        children: <Widget>[
          Icon(
            Icons.assignment_outlined,
            size: AppSpacing.iconMd,
            color: colors.brandPrimary,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              'Template ${index + 1}',
              style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemoveTemplate,
            tooltip: 'Remove template',
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            icon: Icon(
              Icons.delete_outline_rounded,
              size: AppSpacing.iconMd,
              color: colors.danger.text,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            controller: draft.nameController,
            label: 'Template name',
            isRequired: true,
            hintText: 'Enter template name',
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Template name is required.';
              }
              return null;
            },
          ),
          const AppGap.s12(),
          AppTextField(
            controller: draft.frequencyController,
            label: 'Frequency',
            hintText: 'e.g. 3×/week',
            textInputAction: TextInputAction.next,
          ),
          const AppGap.s12(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  controller: draft.sessionsFromController,
                  label: 'Sessions from',
                  hintText: '0',
                  keyboardType: TextInputType.number,
                  inputFormatters: digitsOnly,
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppTextField(
                  controller: draft.sessionsToController,
                  label: 'to',
                  hintText: '0',
                  keyboardType: TextInputType.number,
                  inputFormatters: digitsOnly,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const AppGap.s16(),
          _SubSectionLabel(title: 'Modalities'),
          const AppGap.s8(),
          ...List<Widget>.generate(draft.modalities.length, (i) {
            final modality = draft.modalities[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: _ModalityRow(
                modality: modality,
                onRemove: () {
                  final removed = draft.modalities.removeAt(i);
                  removed.dispose();
                  onChanged();
                },
              ),
            );
          }),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Modality',
              leadingIcon: Icons.add_rounded,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: () {
                draft.modalities.add(ModalityDraft());
                onChanged();
              },
            ),
          ),
          const AppGap.s16(),
          AppMultilineField(
            controller: draft.manualTherapyController,
            label: 'Manual therapy',
            hintText: 'One technique per line',
            helperText: 'One technique per line.',
            minLines: 3,
            maxLines: 5,
          ),
          const AppGap.s16(),
          _SubSectionLabel(title: 'Exercises'),
          const AppGap.s8(),
          ...List<Widget>.generate(draft.exercises.length, (i) {
            final item = draft.exercises[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: _TemplateExerciseRow(
                item: item,
                digitsOnly: digitsOnly,
                onRemove: () {
                  final removed = draft.exercises.removeAt(i);
                  removed.dispose();
                  onChanged();
                },
              ),
            );
          }),
          if (pickerOptions.isNotEmpty)
            AppDropdownField<String>(
              hintText: '+ Add exercise...',
              options: pickerOptions
                  .map(
                    (ex) =>
                        AppDropdownOption<String>(value: ex.id, label: ex.name),
                  )
                  .toList(),
              onChanged: (selectedId) {
                if (selectedId == null) return;
                final picked = pickerOptions.firstWhere(
                  (ex) => ex.id == selectedId,
                );
                draft.exercises.add(
                  TemplateExerciseDraft(
                    exerciseId: picked.id,
                    name: picked.name,
                    sets: picked.defaultSets > 0 ? '${picked.defaultSets}' : '',
                    reps: picked.defaultReps > 0 ? '${picked.defaultReps}' : '',
                    holdSeconds: '${picked.defaultHoldSeconds}',
                  ),
                );
                onChanged();
              },
            )
          else
            Text(
              availableExercises.isEmpty
                  ? 'No exercises loaded yet.'
                  : 'All loaded exercises have been added.',
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.textSubtle,
              ),
            ),
          const AppGap.s16(),
          _SubSectionLabel(title: 'Phases'),
          const AppGap.s8(),
          ...List<Widget>.generate(draft.phases.length, (i) {
            final phase = draft.phases[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: _PhaseRow(
                phase: phase,
                onRemove: () {
                  final removed = draft.phases.removeAt(i);
                  removed.dispose();
                  onChanged();
                },
              ),
            );
          }),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: 'Phase',
              leadingIcon: Icons.add_rounded,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.compact,
              onPressed: () {
                draft.phases.add(PhaseDraft());
                onChanged();
              },
            ),
          ),
          const AppGap.s16(),
          AppMultilineField(
            controller: draft.precautionsController,
            label: 'Precautions / contraindications',
            hintText: 'Enter clinical precautions or contraindications...',
            minLines: 2,
            maxLines: 5,
          ),
          const AppGap.s12(),
          AppMultilineField(
            controller: draft.homeAdviceController,
            label: 'Home advice',
            hintText: 'Enter safe guidance for the patient at home...',
            minLines: 2,
            maxLines: 5,
          ),
          const AppGap.s8(),
          AppCheckboxTile(
            title: 'Default template for this condition',
            value: draft.isDefault,
            onChanged: (value) {
              draft.isDefault = value;
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class _SubSectionLabel extends StatelessWidget {
  const _SubSectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Text(
      title,
      style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ModalityRow extends StatelessWidget {
  const _ModalityRow({required this.modality, required this.onRemove});

  final ModalityDraft modality;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: colors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final nameField = AppTextField(
            controller: modality.nameController,
            hintText: 'Modality name',
            textInputAction: TextInputAction.next,
          );
          final durationField = AppTextField(
            controller: modality.durationController,
            hintText: 'Duration',
            textInputAction: TextInputAction.next,
          );
          final removeButton = IconButton(
            onPressed: onRemove,
            tooltip: 'Remove modality',
            constraints: const BoxConstraints(
              minWidth: AppSpacing.minTouchTarget,
              minHeight: AppSpacing.minTouchTarget,
            ),
            icon: Icon(
              Icons.close_rounded,
              size: AppSpacing.iconMd,
              color: colors.textSecondary,
            ),
          );

          if (constraints.maxWidth < 310 || textScale > 1.2) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(child: nameField),
                    removeButton,
                  ],
                ),
                const AppGap.s8(),
                durationField,
              ],
            );
          }

          return Row(
            children: <Widget>[
              Expanded(flex: 3, child: nameField),
              const SizedBox(width: AppSpacing.s8),
              Expanded(flex: 2, child: durationField),
              removeButton,
            ],
          );
        },
      ),
    );
  }
}

class _TemplateExerciseRow extends StatelessWidget {
  const _TemplateExerciseRow({
    required this.item,
    required this.digitsOnly,
    required this.onRemove,
  });

  final TemplateExerciseDraft item;
  final List<TextInputFormatter> digitsOnly;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.name,
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove exercise',
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                icon: Icon(
                  Icons.close_rounded,
                  size: AppSpacing.iconMd,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const AppGap.s4(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final sets = AppTextField(
                controller: item.setsController,
                label: 'Sets',
                hintText: '0',
                keyboardType: TextInputType.number,
                inputFormatters: digitsOnly,
                textInputAction: TextInputAction.next,
              );
              final reps = AppTextField(
                controller: item.repsController,
                label: 'Reps',
                hintText: '0',
                keyboardType: TextInputType.number,
                inputFormatters: digitsOnly,
                textInputAction: TextInputAction.next,
              );
              final hold = AppTextField(
                controller: item.holdController,
                label: 'Hold (s)',
                hintText: '0',
                keyboardType: TextInputType.number,
                inputFormatters: digitsOnly,
                textInputAction: TextInputAction.next,
              );

              if (constraints.maxWidth < 270 || textScale > 1.2) {
                return Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(child: sets),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: reps),
                      ],
                    ),
                    const AppGap.s8(),
                    hold,
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: sets),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: reps),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: hold),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PhaseRow extends StatelessWidget {
  const _PhaseRow({required this.phase, required this.onRemove});

  final PhaseDraft phase;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s8),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  controller: phase.nameController,
                  hintText: 'Phase name',
                  textInputAction: TextInputAction.next,
                ),
              ),
              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove phase',
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                icon: Icon(
                  Icons.close_rounded,
                  size: AppSpacing.iconMd,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const AppGap.s8(),
          AppTextField(
            controller: phase.descriptionController,
            hintText: 'Phase focus or goal',
            textInputAction: TextInputAction.next,
          ),
        ],
      ),
    );
  }
}
