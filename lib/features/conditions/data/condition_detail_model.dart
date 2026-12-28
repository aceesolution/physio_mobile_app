class ConditionTemplateModalityModel {
  const ConditionTemplateModalityModel({
    required this.name,
    required this.params,
  });

  factory ConditionTemplateModalityModel.fromJson(Map<String, dynamic> json) {
    return ConditionTemplateModalityModel(
      name: (json['name'] as String?)?.trim() ?? '',
      params: (json['params'] as String?)?.trim() ?? '',
    );
  }

  final String name;
  final String params;
}

class ConditionTemplateExerciseDetailModel {
  const ConditionTemplateExerciseDetailModel({
    required this.exercise,
    required this.name,
    required this.sets,
    required this.reps,
    required this.holdSeconds,
    required this.notes,
  });

  factory ConditionTemplateExerciseDetailModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConditionTemplateExerciseDetailModel(
      exercise: (json['exercise'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      sets: json['sets'] is num ? (json['sets'] as num).toInt() : 0,
      reps: json['reps'] is num ? (json['reps'] as num).toInt() : 0,
      holdSeconds: json['hold_seconds'] is num
          ? (json['hold_seconds'] as num).toInt()
          : 0,
      notes: (json['notes'] as String?)?.trim() ?? '',
    );
  }

  final String exercise;
  final String name;
  final int sets;
  final int reps;
  final int holdSeconds;
  final String notes;
}

class ConditionTemplateExerciseRefModel {
  const ConditionTemplateExerciseRefModel({
    required this.exercise,
    required this.sets,
    required this.reps,
    required this.holdSeconds,
    required this.notes,
  });

  factory ConditionTemplateExerciseRefModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ConditionTemplateExerciseRefModel(
      exercise: (json['exercise'] as String?)?.trim() ?? '',
      sets: json['sets'] is num ? (json['sets'] as num).toInt() : 0,
      reps: json['reps'] is num ? (json['reps'] as num).toInt() : 0,
      holdSeconds: json['hold_seconds'] is num
          ? (json['hold_seconds'] as num).toInt()
          : 0,
      notes: (json['notes'] as String?)?.trim() ?? '',
    );
  }

  final String exercise;
  final int sets;
  final int reps;
  final int holdSeconds;
  final String notes;
}

class ConditionTemplatePhaseModel {
  const ConditionTemplatePhaseModel({required this.name, required this.focus});

  factory ConditionTemplatePhaseModel.fromJson(Map<String, dynamic> json) {
    return ConditionTemplatePhaseModel(
      name: (json['name'] as String?)?.trim() ?? '',
      focus: (json['focus'] as String?)?.trim() ?? '',
    );
  }

  final String name;
  final String focus;
}

class ConditionTemplateModel {
  const ConditionTemplateModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.modalities,
    required this.manualTherapy,
    required this.exerciseDetails,
    required this.exercises,
    required this.phases,
    required this.frequency,
    required this.sessionsMin,
    required this.sessionsMax,
    required this.precautions,
    required this.homeAdvice,
    required this.isDefault,
    required this.condition,
  });

  factory ConditionTemplateModel.fromJson(Map<String, dynamic> json) {
    final rawModalities = json['modalities'];
    final modalities = rawModalities is List
        ? rawModalities
              .whereType<Map>()
              .map(
                (item) => ConditionTemplateModalityModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ConditionTemplateModalityModel>[];

    final rawExerciseDetails = json['exercise_details'];
    final exerciseDetails = rawExerciseDetails is List
        ? rawExerciseDetails
              .whereType<Map>()
              .map(
                (item) => ConditionTemplateExerciseDetailModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ConditionTemplateExerciseDetailModel>[];

    final rawExercises = json['exercises'];
    final exercises = rawExercises is List
        ? rawExercises
              .whereType<Map>()
              .map(
                (item) => ConditionTemplateExerciseRefModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ConditionTemplateExerciseRefModel>[];

    final rawPhases = json['phases'];
    final phases = rawPhases is List
        ? rawPhases
              .whereType<Map>()
              .map(
                (item) => ConditionTemplatePhaseModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ConditionTemplatePhaseModel>[];

    return ConditionTemplateModel(
      id: (json['id'] as String?)?.trim() ?? '',
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
      updatedAt: (json['updated_at'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      modalities: modalities,
      manualTherapy: _parseStringList(json['manual_therapy']),
      exerciseDetails: exerciseDetails,
      exercises: exercises,
      phases: phases,
      frequency: (json['frequency'] as String?)?.trim() ?? '',
      sessionsMin: json['sessions_min'] is num
          ? (json['sessions_min'] as num).toInt()
          : null,
      sessionsMax: json['sessions_max'] is num
          ? (json['sessions_max'] as num).toInt()
          : null,
      precautions: (json['precautions'] as String?)?.trim() ?? '',
      homeAdvice: (json['home_advice'] as String?)?.trim() ?? '',
      isDefault: json['is_default'] == true,
      condition: (json['condition'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String createdAt;
  final String updatedAt;
  final String name;
  final List<ConditionTemplateModalityModel> modalities;
  final List<String> manualTherapy;
  final List<ConditionTemplateExerciseDetailModel> exerciseDetails;
  final List<ConditionTemplateExerciseRefModel> exercises;
  final List<ConditionTemplatePhaseModel> phases;
  final String frequency;
  final int? sessionsMin;
  final int? sessionsMax;
  final String precautions;
  final String homeAdvice;
  final bool isDefault;
  final String condition;
}

class ConditionDetailModel {
  const ConditionDetailModel({
    required this.id,
    required this.slug,
    required this.templates,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.nameNe,
    required this.bodyRegion,
    required this.category,
    required this.icd10,
    required this.summary,
    required this.description,
    required this.symptoms,
    required this.causes,
    required this.howPhysioHelps,
    required this.redFlags,
    required this.expect,
    required this.selfCare,
    required this.outcomeMeasures,
    required this.specialTests,
    required this.isPublic,
    required this.active,
    required this.starterKey,
  });

  factory ConditionDetailModel.fromJson(Map<String, dynamic> json) {
    final rawTemplates = json['templates'];
    final templates = rawTemplates is List
        ? rawTemplates
              .whereType<Map>()
              .map(
                (item) => ConditionTemplateModel.fromJson(
                  item is Map<String, dynamic>
                      ? item
                      : Map<String, dynamic>.from(item),
                ),
              )
              .toList()
        : <ConditionTemplateModel>[];

    return ConditionDetailModel(
      id: (json['id'] as String?)?.trim() ?? '',
      slug: (json['slug'] as String?)?.trim() ?? '',
      templates: templates,
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
      updatedAt: (json['updated_at'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      nameNe: (json['name_ne'] as String?)?.trim() ?? '',
      bodyRegion: (json['body_region'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      icd10: (json['icd10'] as String?)?.trim() ?? '',
      summary: (json['summary'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      symptoms: (json['symptoms'] as String?)?.trim() ?? '',
      causes: (json['causes'] as String?)?.trim() ?? '',
      howPhysioHelps: (json['how_physio_helps'] as String?)?.trim() ?? '',
      redFlags: _parseStringList(json['red_flags']),
      expect: (json['expect'] as String?)?.trim() ?? '',
      selfCare: (json['self_care'] as String?)?.trim() ?? '',
      outcomeMeasures: _parseStringList(json['outcome_measures']),
      specialTests: _parseStringList(json['special_tests']),
      isPublic: json['is_public'] == true,
      active: json['active'] != false,
      starterKey: (json['starter_key'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String slug;
  final List<ConditionTemplateModel> templates;
  final String createdAt;
  final String updatedAt;
  final String name;
  final String nameNe;
  final String bodyRegion;
  final String category;
  final String icd10;
  final String summary;
  final String description;
  final String symptoms;
  final String causes;
  final String howPhysioHelps;
  final List<String> redFlags;
  final String expect;
  final String selfCare;
  final List<String> outcomeMeasures;
  final List<String> specialTests;
  final bool isPublic;
  final bool active;
  final String starterKey;
}

List<String> _parseStringList(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<String>()
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
  return <String>[];
}
