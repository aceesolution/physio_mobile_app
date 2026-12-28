import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/condition_model.dart';
import '../data/conditions_api_service.dart';
import '../data/exercise_model.dart';
import '../widgets/condition_list_card.dart';
import '../widgets/exercise_list_card.dart';
import '../widgets/new_condition_dialog.dart';
import 'condition_form_page.dart';
import 'new_exercise_page.dart';

enum ConditionsLibraryTab { conditions, exercises }

class ConditionsPage extends StatefulWidget {
  const ConditionsPage({
    this.initialTab = ConditionsLibraryTab.conditions,
    this.conditionsApiService,
    super.key,
  });

  final ConditionsLibraryTab initialTab;
  final ConditionsApiService? conditionsApiService;

  @override
  State<ConditionsPage> createState() => _ConditionsPageState();
}

class _ConditionsPageState extends State<ConditionsPage> {
  static const _allRegionsValue = 'all';

  final _searchController = TextEditingController();

  late final ConditionsApiService _api;
  late ConditionsLibraryTab _activeTab;
  List<ConditionModel> _conditions = <ConditionModel>[];
  List<ExerciseModel> _exercises = <ExerciseModel>[];
  bool _isLoadingConditions = true;
  bool _isLoadingExercises = true;
  String? _conditionsError;
  String? _exercisesError;
  String _searchQuery = '';
  String _selectedRegion = _allRegionsValue;

  @override
  void initState() {
    super.initState();
    _api = widget.conditionsApiService ?? ConditionsApiService();
    _activeTab = widget.initialTab;
    _loadConditions();
    _loadExercises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadConditions({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoadingConditions = true;
        _conditionsError = null;
      });
    }

    try {
      final fetched = await _api.fetchConditions();
      if (!mounted) return;
      setState(() {
        _conditions = List<ConditionModel>.of(fetched);
        _isLoadingConditions = false;
        _conditionsError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingConditions = false;
        _conditionsError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingConditions = false;
        _conditionsError = 'Unable to load conditions. Please try again.';
      });
    }
  }

  Future<void> _loadExercises({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoadingExercises = true;
        _exercisesError = null;
      });
    }

    try {
      final fetched = await _api.fetchExercises();
      if (!mounted) return;
      setState(() {
        _exercises = List<ExerciseModel>.of(fetched);
        _isLoadingExercises = false;
        _exercisesError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingExercises = false;
        _exercisesError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingExercises = false;
        _exercisesError = 'Unable to load exercises. Please try again.';
      });
    }
  }

  List<ConditionModel> get _filteredConditions {
    final query = _searchQuery.trim().toLowerCase();
    return _conditions.where((item) {
      final matchesRegion =
          _selectedRegion == _allRegionsValue ||
          item.bodyRegion == _selectedRegion;
      if (!matchesRegion) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.nameNe.toLowerCase().contains(query) ||
          item.icd10.toLowerCase().contains(query) ||
          item.categoryLabel.toLowerCase().contains(query);
    }).toList();
  }

  List<ExerciseModel> get _filteredExercises {
    final query = _searchQuery.trim().toLowerCase();
    return _exercises.where((item) {
      final matchesRegion =
          _selectedRegion == _allRegionsValue ||
          item.bodyRegion == _selectedRegion;
      if (!matchesRegion) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.nameNe.toLowerCase().contains(query) ||
          item.purpose.toLowerCase().contains(query);
    }).toList();
  }

  List<String> _sortedRegionSlugs(Iterable<String> rawSlugs) {
    final slugs = rawSlugs.where((r) => r.isNotEmpty).toSet().toList();
    slugs.sort(
      (a, b) => ConditionModel.formatBodyRegion(
        a,
      ).compareTo(ConditionModel.formatBodyRegion(b)),
    );
    return slugs;
  }

  List<String> get _conditionRegionSlugs =>
      _sortedRegionSlugs(_conditions.map((c) => c.bodyRegion));

  List<String> get _exerciseRegionSlugs =>
      _sortedRegionSlugs(_exercises.map((e) => e.bodyRegion));

  List<String> get _conditionCategorySlugs {
    final slugs = _conditions
        .map((c) => c.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    slugs.sort(
      (a, b) => ConditionModel.formatCategory(
        a,
      ).compareTo(ConditionModel.formatCategory(b)),
    );
    return slugs;
  }

  List<AppDropdownOption<String>> _buildRegionOptions(List<String> slugs) {
    return <AppDropdownOption<String>>[
      const AppDropdownOption<String>(
        value: _allRegionsValue,
        label: 'All regions',
      ),
      ...slugs.map(
        (slug) => AppDropdownOption<String>(
          value: slug,
          label: ConditionModel.formatBodyRegion(slug),
        ),
      ),
    ];
  }

  void _switchTab(ConditionsLibraryTab tab) {
    if (_activeTab == tab) return;
    setState(() {
      _activeTab = tab;
      _searchQuery = '';
      _searchController.clear();
      _selectedRegion = _allRegionsValue;
    });
  }

  void _resetFilters() {
    setState(() {
      _searchQuery = '';
      _searchController.clear();
      _selectedRegion = _allRegionsValue;
    });
  }

  Future<void> _openNewCondition() async {
    final created = await NewConditionDialog.show(
      context,
      regionOptions: _conditionRegionSlugs,
      conditionsApiService: _api,
    );
    if (!mounted || created == null) return;
    setState(() => _conditions.insert(0, created));
    AppSnackbar.success(context, message: 'Added "${created.name}".');
  }

  Future<void> _openEditCondition(ConditionModel item) async {
    final result = await Navigator.of(context).push<ConditionFormResult>(
      MaterialPageRoute<ConditionFormResult>(
        builder: (_) => ConditionFormPage(
          initialCondition: item,
          conditionsApiService: _api,
          regionOptions: _conditionRegionSlugs,
          categoryOptions: _conditionCategorySlugs,
          availableExercises: _exercises,
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.action == ConditionFormAction.deleted) {
      setState(() => _conditions.removeWhere((c) => c.id == item.id));
      AppSnackbar.info(context, message: 'Removed "${item.name}".');
    } else if (result.condition != null) {
      final index = _conditions.indexWhere((c) => c.id == item.id);
      if (index != -1) {
        setState(() => _conditions[index] = result.condition!);
      }
      AppSnackbar.success(
        context,
        message: 'Saved "${result.condition!.name}".',
      );
    }
  }

  Future<void> _openNewExercise() async {
    final created = await Navigator.of(context).push<ExerciseModel>(
      MaterialPageRoute<ExerciseModel>(
        builder: (_) => NewExercisePage(
          regionOptions: _exerciseRegionSlugs,
          conditionsApiService: _api,
        ),
      ),
    );
    if (!mounted || created == null) return;
    setState(() => _exercises.insert(0, created));
    AppSnackbar.success(context, message: 'Added "${created.name}".');
  }

  Future<void> _showExerciseDetail(ExerciseModel item) {
    return AppBottomSheet.show<void>(
      context,
      title: item.name,
      showCloseButton: true,
      closeTooltip: 'Close',
      builder: (sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (item.nameNe.isNotEmpty) ...<Widget>[
            Text(
              item.nameNe,
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: sheetContext.appColors.textSecondary,
              ),
            ),
            const AppGap.s8(),
          ],
          if (item.difficulty.isNotEmpty) ...<Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: StatusBadge(
                label: item.difficultyLevel.label,
                tone: item.difficultyLevel.tone,
              ),
            ),
            const AppGap.s12(),
          ],
          KeyValueList(
            items: <KeyValueItem>[
              KeyValueItem(
                label: 'Body region',
                value: item.bodyRegion.isNotEmpty ? item.bodyRegionLabel : '—',
              ),
              KeyValueItem(
                label: 'Purpose',
                value: item.purpose.isNotEmpty ? item.purpose : '—',
              ),
              KeyValueItem(
                label: 'Prescription',
                value: item.prescriptionLabel,
              ),
              KeyValueItem(
                label: 'Templates',
                value: item.active ? 'Active' : 'Inactive',
              ),
              KeyValueItem(
                label: 'Website library',
                value: item.isPublic ? 'Shown' : 'Hidden',
              ),
              if (item.videoUrl.isNotEmpty)
                KeyValueItem(
                  label: 'Video link',
                  value: item.videoUrl,
                  enableCopy: true,
                  copiedMessage: 'Video link copied.',
                ),
            ],
          ),
          if (item.instructions.isNotEmpty) ...<Widget>[
            const AppGap.s12(),
            Text(
              item.instructions,
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: sheetContext.appColors.textSecondary,
              ),
            ),
          ],
          if (item.instructionsNe.isNotEmpty) ...<Widget>[
            const AppGap.s8(),
            Text(
              item.instructionsNe,
              style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                color: sheetContext.appColors.textSubtle,
              ),
            ),
          ],
          if (item.id.isNotEmpty) ...<Widget>[
            const AppGap.s16(),
            AppButton(
              label: 'Edit exercise',
              leadingIcon: Icons.edit_outlined,
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                _openEditExercise(item);
              },
            ),
            const AppGap.s8(),
            AppButton(
              label: 'Delete exercise',
              leadingIcon: Icons.delete_outline_rounded,
              variant: AppButtonVariant.dangerOutline,
              isFullWidth: true,
              onPressed: () => _confirmDeleteExercise(sheetContext, item),
            ),
          ],
          const AppGap.s16(),
        ],
      ),
    );
  }

  Future<void> _openEditExercise(ExerciseModel item) async {
    final updated = await Navigator.of(context).push<ExerciseModel>(
      MaterialPageRoute<ExerciseModel>(
        builder: (_) => NewExercisePage(
          initialExercise: item,
          regionOptions: _exerciseRegionSlugs,
          conditionsApiService: _api,
        ),
      ),
    );
    if (!mounted || updated == null) return;
    final index = _exercises.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      setState(() => _exercises[index] = updated);
    }
    AppSnackbar.success(context, message: 'Saved "${updated.name}".');
  }

  Future<void> _confirmDeleteExercise(
    BuildContext sheetContext,
    ExerciseModel item,
  ) async {
    final confirmed = await AppConfirmDialog.show(
      sheetContext,
      title: 'Delete exercise',
      message: 'Are you sure you want to delete "${item.name}"?',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      await _api.deleteExercise(item.id);
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      setState(() => _exercises.removeWhere((e) => e.id == item.id));
      AppSnackbar.info(context, message: 'Deleted "${item.name}".');
    } on ApiException catch (error) {
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      if (sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
      }
      AppSnackbar.error(
        context,
        message: 'Unable to delete exercise. Please try again.',
      );
    }
  }

  Widget _buildLoadingSkeletons() {
    return Column(
      children: List<Widget>.generate(
        5,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index < 4 ? AppSpacing.s8 : 0),
          child: const SkeletonBox(width: double.infinity, height: 74),
        ),
      ),
    );
  }

  Widget _buildConditionsBody(List<ConditionModel> filteredConditions) {
    if (_isLoadingConditions) return _buildLoadingSkeletons();

    if (_conditionsError != null && _conditions.isEmpty) {
      return ErrorView(
        title: 'Could not load conditions',
        message: _conditionsError!,
        retryLabel: 'Retry',
        onRetry: _loadConditions,
      );
    }

    if (filteredConditions.isEmpty) {
      return EmptyState(
        icon: Icons.medical_information_outlined,
        title: _conditions.isEmpty
            ? 'No conditions yet'
            : 'No matching conditions',
        message: _conditions.isEmpty
            ? 'Conditions added by your clinic will appear here.'
            : 'Try a different search term or body region filter.',
        actionLabel: _conditions.isEmpty ? null : 'Reset filters',
        onAction: _conditions.isEmpty ? null : _resetFilters,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(filteredConditions.length, (index) {
        final item = filteredConditions[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < filteredConditions.length - 1 ? AppSpacing.s8 : 0,
          ),
          child: ConditionListCard(
            item: item,
            onTap: () => _openEditCondition(item),
          ),
        );
      }),
    );
  }

  Widget _buildExercisesBody(List<ExerciseModel> filteredExercises) {
    if (_isLoadingExercises) return _buildLoadingSkeletons();

    if (_exercisesError != null && _exercises.isEmpty) {
      return ErrorView(
        title: 'Could not load exercises',
        message: _exercisesError!,
        retryLabel: 'Retry',
        onRetry: _loadExercises,
      );
    }

    if (filteredExercises.isEmpty) {
      return EmptyState(
        icon: Icons.fitness_center_rounded,
        title: _exercises.isEmpty
            ? 'No exercises yet'
            : 'No matching exercises',
        message: _exercises.isEmpty
            ? 'Exercises added by your clinic will appear here.'
            : 'Try a different search term or body region filter.',
        actionLabel: _exercises.isEmpty ? null : 'Reset filters',
        onAction: _exercises.isEmpty ? null : _resetFilters,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(filteredExercises.length, (index) {
        final item = filteredExercises[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < filteredExercises.length - 1 ? AppSpacing.s8 : 0,
          ),
          child: ExerciseListCard(
            item: item,
            onTap: () => _showExerciseDetail(item),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConditions = _activeTab == ConditionsLibraryTab.conditions;
    final filteredConditions = _filteredConditions;
    final filteredExercises = _filteredExercises;
    final isLoadingCurrent = isConditions
        ? _isLoadingConditions
        : _isLoadingExercises;
    final itemCount = isConditions
        ? filteredConditions.length
        : filteredExercises.length;
    final countLabel = isLoadingCurrent
        ? (isConditions ? 'Loading conditions…' : 'Loading exercises…')
        : isConditions
        ? (itemCount == 1 ? '1 condition' : '$itemCount conditions')
        : (itemCount == 1 ? '1 exercise' : '$itemCount exercises');

    final regionOptions = _buildRegionOptions(
      isConditions ? _conditionRegionSlugs : _exerciseRegionSlugs,
    );
    final effectiveRegion = regionOptions.any((o) => o.value == _selectedRegion)
        ? _selectedRegion
        : _allRegionsValue;

    return AppScaffold(
      appBar: AppAppBar(
        title: isConditions ? 'Conditions library' : 'Exercise library',
      ),
      body: RefreshIndicator(
        onRefresh: () => isConditions
            ? _loadConditions(showLoader: false)
            : _loadExercises(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s24,
          ),
          children: <Widget>[
            AppSegmentedButton<ConditionsLibraryTab>(
              selectedValue: _activeTab,
              onChanged: _switchTab,
              options: const <AppSegmentOption<ConditionsLibraryTab>>[
                AppSegmentOption<ConditionsLibraryTab>(
                  value: ConditionsLibraryTab.conditions,
                  label: 'Conditions',
                ),
                AppSegmentOption<ConditionsLibraryTab>(
                  value: ConditionsLibraryTab.exercises,
                  label: 'Exercises',
                ),
              ],
            ),
            if (isConditions) ...<Widget>[
              const AppGap.s12(),
              const AppBanner(
                tone: StatusTone.warning,
                title: 'Standard clinical content',
                message:
                    'The library starts with standard content. Have your lead physiotherapist review and adjust it to your clinic\'s protocols before relying on it.',
              ),
            ],
            const AppGap.s16(),
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final searchField = AppSearchField(
                  controller: _searchController,
                  debounceDuration: Duration.zero,
                  clearTooltip: 'Clear search',
                  hintText: isConditions
                      ? 'Name, Nepali name or ICD-10'
                      : 'Name or purpose',
                  onChanged: (value) => setState(() => _searchQuery = value),
                );
                final regionField = AppDropdownField<String>(
                  value: effectiveRegion,
                  options: regionOptions,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedRegion = value);
                    }
                  },
                );

                if (constraints.maxWidth >= 520 && textScale <= 1.15) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 3, child: searchField),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(flex: 2, child: regionField),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    searchField,
                    const AppGap.s8(),
                    regionField,
                  ],
                );
              },
            ),
            const AppGap.s16(),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                Text(
                  countLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
                AppButton(
                  label: isConditions ? 'New condition' : 'New exercise',
                  leadingIcon: Icons.add_rounded,
                  size: AppButtonSize.compact,
                  onPressed: isConditions
                      ? _openNewCondition
                      : _openNewExercise,
                ),
              ],
            ),
            const AppGap.s12(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey<String>(
                  '${_activeTab.name}-${isLoadingCurrent ? 'loading' : 'ready'}-${filteredConditions.length}-${filteredExercises.length}',
                ),
                child: isConditions
                    ? _buildConditionsBody(filteredConditions)
                    : _buildExercisesBody(filteredExercises),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
