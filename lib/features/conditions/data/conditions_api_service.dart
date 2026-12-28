import '../../../core/config/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'condition_detail_model.dart';
import 'condition_model.dart';
import 'exercise_model.dart';

class ConditionsApiService {
  ConditionsApiService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<ConditionModel>> fetchConditions() async {
    final response = await _client.get(ApiEndpoints.conditions);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load conditions (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => ConditionModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw const ApiException(
      message: 'Unexpected response format from /conditions.',
    );
  }

  Future<ConditionDetailModel> fetchConditionDetail(String id) async {
    final endpoint = ApiEndpoints.conditionDetail(id);
    final response = await _client.get(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load condition details (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ConditionDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return ConditionDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<ConditionDetailModel> createCondition({
    required String name,
    required String bodyRegion,
  }) async {
    final trimmedRegion = bodyRegion.trim();
    final response = await _client.post(
      ApiEndpoints.conditions,
      data: <String, String>{
        'name': name.trim(),
        if (trimmedRegion.isNotEmpty) 'body_region': trimmedRegion,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create condition (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ConditionDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return ConditionDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /conditions.',
    );
  }

  Future<ConditionDetailModel> updateCondition({
    required String id,
    required String name,
    required String nameNe,
    required String slug,
    required String bodyRegion,
    required String category,
    required String icd10,
    required bool active,
    required String summary,
    required List<String> redFlags,
    required List<String> outcomeMeasures,
    required List<String> specialTests,
    required bool isPublic,
    required String description,
    required String symptoms,
    required String causes,
    required String howPhysioHelps,
    required String expect,
    required String selfCare,
  }) async {
    final endpoint = ApiEndpoints.conditionDetail(id);
    final trimmedRegion = bodyRegion.trim();
    final trimmedCategory = category.trim();
    final response = await _client.patch(
      endpoint,
      data: <String, dynamic>{
        'name': name.trim(),
        'name_ne': nameNe.trim(),
        'slug': slug.trim(),
        if (trimmedRegion.isNotEmpty) 'body_region': trimmedRegion,
        if (trimmedCategory.isNotEmpty) 'category': trimmedCategory,
        'icd10': icd10.trim().toUpperCase(),
        'active': active,
        'summary': summary.trim(),
        'red_flags': redFlags,
        'outcome_measures': outcomeMeasures,
        'special_tests': specialTests,
        'is_public': isPublic,
        'description': description.trim(),
        'symptoms': symptoms.trim(),
        'causes': causes.trim(),
        'how_physio_helps': howPhysioHelps.trim(),
        'expect': expect.trim(),
        'self_care': selfCare.trim(),
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update condition (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ConditionDetailModel.fromJson(raw);
    }
    if (raw is Map) {
      return ConditionDetailModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }

  Future<void> deleteCondition(String id) async {
    final endpoint = ApiEndpoints.conditionDetail(id);
    final response = await _client.delete(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to delete condition (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<List<ExerciseModel>> fetchExercises() async {
    final response = await _client.get(ApiEndpoints.exercises);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to load exercises (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (item) => ExerciseModel.fromJson(
              item is Map<String, dynamic>
                  ? item
                  : Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    throw const ApiException(
      message: 'Unexpected response format from /exercises.',
    );
  }

  Future<ExerciseModel> createExercise({
    required String name,
    required String nameNe,
    required String bodyRegion,
    required String purpose,
    required String difficulty,
    required String instructions,
    required String instructionsNe,
    required String videoUrl,
    required int defaultSets,
    required int defaultReps,
    required int defaultHoldSeconds,
    required bool active,
    required bool isPublic,
  }) async {
    final trimmedRegion = bodyRegion.trim();
    final response = await _client.post(
      ApiEndpoints.exercises,
      data: <String, dynamic>{
        'name': name.trim(),
        'name_ne': nameNe.trim(),
        if (trimmedRegion.isNotEmpty) 'body_region': trimmedRegion,
        'purpose': purpose.trim(),
        'difficulty': difficulty.trim(),
        'instructions': instructions.trim(),
        'instructions_ne': instructionsNe.trim(),
        'video_url': videoUrl.trim(),
        'default_sets': defaultSets,
        'default_reps': defaultReps,
        'default_hold_seconds': defaultHoldSeconds,
        'active': active,
        'is_public': isPublic,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to create exercise (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExerciseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExerciseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw const ApiException(
      message: 'Unexpected response format from /exercises.',
    );
  }

  Future<void> deleteExercise(String id) async {
    final endpoint = ApiEndpoints.exerciseDetail(id);
    final response = await _client.delete(endpoint);

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to delete exercise (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }
  }

  Future<ExerciseModel> updateExercise({
    required String id,
    required String name,
    required String nameNe,
    required String bodyRegion,
    required String purpose,
    required String difficulty,
    required String instructions,
    required String instructionsNe,
    required String videoUrl,
    required int defaultSets,
    required int defaultReps,
    required int defaultHoldSeconds,
    required bool active,
    required bool isPublic,
  }) async {
    final endpoint = ApiEndpoints.exerciseDetail(id);
    final trimmedRegion = bodyRegion.trim();
    final response = await _client.patch(
      endpoint,
      data: <String, dynamic>{
        'name': name.trim(),
        'name_ne': nameNe.trim(),
        if (trimmedRegion.isNotEmpty) 'body_region': trimmedRegion,
        'purpose': purpose.trim(),
        'difficulty': difficulty.trim(),
        'instructions': instructions.trim(),
        'instructions_ne': instructionsNe.trim(),
        'video_url': videoUrl.trim(),
        'default_sets': defaultSets,
        'default_reps': defaultReps,
        'default_hold_seconds': defaultHoldSeconds,
        'active': active,
        'is_public': isPublic,
      },
    );

    final statusCode = response.statusCode ?? 0;
    if (statusCode < 200 || statusCode >= 300) {
      throw ApiException(
        message:
            ApiException.extractMessage(response.data) ??
            'Failed to update exercise (HTTP $statusCode).',
        statusCode: statusCode,
        rawData: response.data,
      );
    }

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return ExerciseModel.fromJson(raw);
    }
    if (raw is Map) {
      return ExerciseModel.fromJson(Map<String, dynamic>.from(raw));
    }

    throw ApiException(message: 'Unexpected response format from $endpoint.');
  }
}
