import '../../../app/theme/app_colors.dart';
import 'condition_model.dart';

enum ExerciseDifficulty {
  easy('Easy', StatusTone.success),
  moderate('Moderate', StatusTone.warning),
  hard('Hard', StatusTone.danger);

  const ExerciseDifficulty(this.label, this.tone);

  final String label;
  final StatusTone tone;

  static ExerciseDifficulty fromApi(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'moderate' || 'medium' => ExerciseDifficulty.moderate,
      'hard' || 'difficult' || 'advanced' => ExerciseDifficulty.hard,
      _ => ExerciseDifficulty.easy,
    };
  }
}

class ExerciseModel {
  const ExerciseModel({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.nameNe,
    required this.bodyRegion,
    required this.purpose,
    required this.difficulty,
    required this.instructions,
    required this.instructionsNe,
    required this.image,
    required this.videoUrl,
    required this.isPublic,
    required this.defaultSets,
    required this.defaultReps,
    required this.defaultHoldSeconds,
    required this.active,
    required this.starterKey,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: (json['id'] as String?)?.trim() ?? '',
      createdAt: (json['created_at'] as String?)?.trim() ?? '',
      updatedAt: (json['updated_at'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      nameNe: (json['name_ne'] as String?)?.trim() ?? '',
      bodyRegion: (json['body_region'] as String?)?.trim() ?? '',
      purpose: (json['purpose'] as String?)?.trim() ?? '',
      difficulty: (json['difficulty'] as String?)?.trim() ?? '',
      instructions: (json['instructions'] as String?)?.trim() ?? '',
      instructionsNe: (json['instructions_ne'] as String?)?.trim() ?? '',
      image: (json['image'] as String?)?.trim() ?? '',
      videoUrl: (json['video_url'] as String?)?.trim() ?? '',
      isPublic: json['is_public'] == true,
      defaultSets: json['default_sets'] is num
          ? (json['default_sets'] as num).toInt()
          : 0,
      defaultReps: json['default_reps'] is num
          ? (json['default_reps'] as num).toInt()
          : 0,
      defaultHoldSeconds: json['default_hold_seconds'] is num
          ? (json['default_hold_seconds'] as num).toInt()
          : 0,
      active: json['active'] != false,
      starterKey: (json['starter_key'] as String?)?.trim() ?? '',
    );
  }

  final String id;
  final String createdAt;
  final String updatedAt;
  final String name;
  final String nameNe;
  final String bodyRegion;
  final String purpose;
  final String difficulty;
  final String instructions;
  final String instructionsNe;
  final String image;
  final String videoUrl;
  final bool isPublic;
  final int defaultSets;
  final int defaultReps;
  final int defaultHoldSeconds;
  final bool active;
  final String starterKey;

  String get bodyRegionLabel => ConditionModel.formatBodyRegion(bodyRegion);

  ExerciseDifficulty get difficultyLevel =>
      ExerciseDifficulty.fromApi(difficulty);

  String get difficultyLabel =>
      difficulty.isNotEmpty ? difficultyLevel.label : '—';

  String get metaLabel {
    final parts = <String>[
      if (bodyRegion.isNotEmpty) bodyRegionLabel,
      if (purpose.isNotEmpty) purpose,
      if (difficulty.isNotEmpty) difficultyLevel.label,
    ];
    return parts.join(' · ');
  }

  String get prescriptionLabel {
    final base = '$defaultSets × $defaultReps';
    if (defaultHoldSeconds > 0) {
      return '$base, hold $defaultHoldSeconds s';
    }
    return base;
  }
}
